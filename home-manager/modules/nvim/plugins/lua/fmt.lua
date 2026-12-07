plugins = g.plugins

table.insert(plugins, {
  name = "custom-formatter",
  setup = function()
    local running = {}

    function treefmt()
      local buf = vim.api.nvim_get_current_buf()

      local size = vim.api.nvim_buf_get_offset(buf, vim.api.nvim_buf_line_count(buf))

      if size > 10 * 1024 * 1024 then
        vim.notify("Buffer exceeds 10 MB; skipping formatting", vim.log.levels.WARN)
        return
      end

      if running[buf] then
        vim.notify("Formatter already running", vim.log.levels.WARN)
        return
      end

      if not vim.bo[buf].modifiable then
        return
      end

      local filename = vim.api.nvim_buf_get_name(buf)
      if filename == "" then
        vim.notify("Buffer has no filename", vim.log.levels.ERROR)
        return
      end

      local cwd = vim.fs.root(filename, ".git") or vim.fn.getcwd()

      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      local changedtick = vim.api.nvim_buf_get_changedtick(buf)

      running[buf] = true

      local ok, err = pcall(function()
        vim.system({ "treefmt", "--stdin", filename }, {
          cwd = cwd,
          stdin = table.concat(lines, "\n"),
          text = true,
        }, function(result)
          vim.schedule(function()
            running[buf] = nil

            -- Buffer may have been deleted
            if not vim.api.nvim_buf_is_valid(buf) then
              return
            end

            -- Don't overwrite edits made while formatting
            if vim.api.nvim_buf_get_changedtick(buf) ~= changedtick then
              vim.notify("Buffer changed during formatting; skipping result", vim.log.levels.WARN)
              return
            end

            if result.code ~= 0 then
              vim.notify(
                result.stderr ~= "" and result.stderr or ("treefmt exited with code " .. result.code),
                vim.log.levels.ERROR
              )
              return
            end

            if not result.stdout then
              vim.notify("treefmt returned no output", vim.log.levels.ERROR)
              return
            end

            local output = vim.split(result.stdout, "\n", { plain = true })

            -- Remove the final newline delimiter, not actual blank lines
            if output[#output] == "" then
              table.remove(output)
            end

            -- Avoid unnecessary buffer changes
            if not vim.deep_equal(lines, output) then
              -- save window view
              local win = vim.fn.bufwinid(buf)
              local view = win ~= -1 and vim.api.nvim_win_call(win, vim.fn.winsaveview)

              vim.api.nvim_buf_set_lines(buf, 0, -1, false, output)

              if win ~= -1 and vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_win_call(win, function()
                  vim.fn.winrestview(view)
                end)
              end

              -- write file
              vim.api.nvim_buf_call(buf, function()
                vim.cmd("silent write")
              end)
            end
          end)
        end)
      end)

      if not ok then
        running[buf] = nil
        vim.notify("Failed to start treefmt: " .. tostring(err), vim.log.levels.ERROR)
      end
    end

    vim.keymap.set("n", "gq", treefmt, {
      desc = "Format entire buffer with treefmt",
      silent = true,
    })
  end,
  config = function() end,
})
