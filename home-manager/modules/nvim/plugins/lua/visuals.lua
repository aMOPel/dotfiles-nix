plugins = g.plugins

table.insert(plugins, {
  name = "mini-icons",
  setup = function() end,
  config = function()
    require("mini.icons").setup()
  end,
})

table.insert(plugins, {
  name = "onedark.nvim",
  setup = function() end,
  config = function()
    require("onedark").load()
  end,
})

table.insert(plugins, {
  name = "mini.statusline",
  setup = function() end,
  config = function()
    require("mini.git").setup()
    require("mini.diff").setup({
      view = {
        style = "sign",
        signs = { add = "", change = "", delete = "" },
        priority = -1,
      },
      mappings = {
        apply = nil,
        reset = nil,
        textobject = nil,
        goto_first = nil,
        goto_prev = nil,
        goto_next = nil,
        goto_last = nil,
      },
    })

    local MiniStatusline = require("mini.statusline")
    local MiniIcons = require("mini.icons")

    local function color_str_with_count(str, icon_colors, prev_color)
      for icon, highlight in pairs(icon_colors) do
        str = str:gsub("(" .. vim.pesc(icon) .. "%d+)", "%%$" .. highlight .. "$%1%%#" .. prev_color .. "#")
      end

      return str .. " "
    end

    local function get_filename()
      return "%t%r%m"
    end

    local function get_fileicon()
      local icon, hl = MiniIcons.get("filetype", vim.bo.filetype)
      return string.format("%%#%s#%s%%*", hl, icon)
    end

    local function get_fileinfo()
      local encoding = vim.bo.fileencoding or vim.bo.encoding
      local format = vim.bo.fileformat

      local map = {
        dos = "crlf",
        unix = "lf",
        mac = "cr",
      }
      local filetype = vim.bo.filetype
      return string.format("%s %s (%s) %s", encoding, format, map[format], filetype)
    end

    local function get_location()
      local line = vim.fn.line(".")
      local col = vim.fn.charcol(".")
      return string.format("%3d:%-2d", line, col)
    end

    local function get_session()
      local local_session = require("mini.sessions").detected["Session.vim"]
      local session_running = local_session ~= nil and local_session.type == "local"
      if session_running then
        return "Session"
      else
        return ""
      end
    end

    local function get_tabs()
      local tabs = vim.api.nvim_list_tabpages()
      local current = vim.api.nvim_get_current_tabpage()

      local result = {}

      for i, tab in ipairs(tabs) do
        local modified = false
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
          local buf = vim.api.nvim_win_get_buf(win)

          if vim.bo[buf].modified then
            modified = true
            break
          end
        end
        local hl = tab == current and "MiniStatuslineModeNormal" or "MiniStatuslineInactive"
        local m_str = modified and "[+]" or ""
        table.insert(result, "%" .. i .. "T%#" .. hl .. "# " .. m_str .. i .. " ")
      end
      table.insert(result, "%#TabLineFill#")

      return table.concat(result, "")
    end

    local function get_content()
      local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 0 })
      local diagnostics = MiniStatusline.section_diagnostics({
        trunc_width = 0,
        icon = "",
        signs = {
          ERROR = " ",
          WARN = " ",
          INFO = " ",
          HINT = " ",
        },
      })
      local lsp = MiniStatusline.section_lsp({ trunc_width = 0 })
      local icon_highlights = {
        [" "] = "DiagnosticError",
        [" "] = "DiagnosticWarn",
        [" "] = "DiagnosticHint",
      }

      return MiniStatusline.combine_groups({
        { hl = mode_hl, strings = { mode } },
        { hl = "MiniStatuslineDevinfo", strings = { get_location() } },
        "%<", -- Mark general truncate point
        { hl = "MiniStatuslineFilename", strings = {} },
        "%=", -- End left alignment
        {
          hl = "MiniStatuslineFilename",
          strings = { color_str_with_count(diagnostics, icon_highlights, "MiniStatuslineFilename"), lsp },
        },
        {
          hl = "MiniStatuslineFileinfo",
          strings = { get_filename(), get_fileicon() },
        },
      })
    end

    local function get_inactive_content()
      return MiniStatusline.combine_groups({
        "%=", -- End left alignment
        { hl = "MiniStatuslineInactive", strings = { get_filename() } },
      })
    end

    MiniStatusline.setup({
      content = {
        active = get_content,
        inactive = get_inactive_content,
      },
      use_icons = true,
    })

    TablineFunction = function()
      local git = MiniStatusline.section_git({ trunc_width = 0 })
      local diff = MiniStatusline.section_diff({ trunc_width = 0, icon = "" })
      local diff_highlights = {
        ["#"] = "Added",
        ["~"] = "Changed",
        ["-"] = "Removed",
      }

      return MiniStatusline.combine_groups({
        { hl = "MiniStatuslineDevinfo", strings = { get_tabs() } },
        { hl = "MiniStatuslineDevinfo", strings = { git } },
        {
          hl = "MiniStatuslineFilename",
          strings = { color_str_with_count(diff, diff_highlights, "MiniStatuslineFilename") },
        },
        "%=", -- End left alignment
        { hl = "MiniStatuslineFilename", strings = { get_session() } },
        { hl = "MiniStatuslineFileinfo", strings = { get_fileinfo() } },
      })
    end
    vim.go.tabline = "%{%v:lua.TablineFunction()%}"
  end,
})

table.insert(plugins, {
  name = "mini-map",
  setup = function() end,
  config = function()
    local map = require("mini.map")
    map.setup({
      symbols = {
        encode = { "█", "█", resolution = { row = 1, col = 1 } },
        scroll_line = "•",
        scroll_view = "┃",
      },
      window = {
        focusable = false,
        side = "right",
        show_integration_count = false,
        width = 2,
        winblend = 0,
      },
      integrations = {
        map.gen_integration.builtin_search({ search = "InvSearch" }),
        map.gen_integration.diagnostic(),
      },
    })
    vim.cmd([[
      hi InvSearch ctermfg=0 ctermbg=11 guifg=#ebd09c guibg=#282c34
      hi MiniMapNormal guifg=#31353f
      hi! link MiniMapSymbolLine MiniMapSymbolView
    ]])
    for _, key in ipairs({ "n", "N", "*", "#" }) do
      local rhs = "<Cmd>lua MiniMap.refresh({}, {lines = false, scrollbar = false})<CR>" .. key
      vim.keymap.set("n", key, rhs)
    end

    vim.api.nvim_create_augroup("minimap", { clear = true })
    vim.api.nvim_create_autocmd({ "WinResized", "WinEnter" }, {
      group = "minimap",
      callback = function()
        map.open()
      end,
      desc = "enable scrollbar",
    })
  end,
})
