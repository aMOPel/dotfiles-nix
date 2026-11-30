plugins = g.plugins

table.insert(plugins, {
  name = "vim-matchup",
  setup = function()
    vim.g.matchup_mappings_enabled = 0
    vim.g.matchup_text_obj_enabled = 0
    vim.g.matchup_surround_enabled = 0
    vim.g.matchup_matchparen_offscreen = {
      method = "popup",
      scrolloff = 1,
      fullwidth = 1,
    }
    vim.g.matchup_treesitter_enabled = true

    vim.keymap.set({ "n", "v", "o" }, "%", "<plug>(matchup-%)", { desc = "vim-matchup" })
  end,
  config = function() end,
})

table.insert(plugins, {
  name = "vim-cutlass",
  setup = function() end,
  config = function()
    vim.keymap.set("n", "m", "d", { desc = "cut" })
    vim.keymap.set("x", "m", "d", { desc = "cut" })
    vim.keymap.set("n", "mm", "dd", { desc = "cut whole line" })
    vim.keymap.set("n", "M", "D", { desc = "cut until eol" })
  end,
})

table.insert(plugins, {
  name = "mini.basics",
  setup = function()
    require("mini.basics").setup({
      options = {
        basic = false,
        extra_ui = false,
        win_borders = "bold",
      },
      mappings = {
        basic = false,
        option_toggle_prefix = [[yo]],
        windows = false,
        move_with_alt = false,
      },
      autocommands = {
        basic = false,
        relnum_in_visual_mode = false,
      },
    })
  end,
  config = function() end,
})

table.insert(plugins, {
  name = "mini.bracketed",
  setup = function() end,
  config = function()
    require("mini.bracketed").setup()
  end,
})

table.insert(plugins, {
  name = "mini.misc",
  setup = function() end,
  config = function()
    vim.keymap.set("n", "<C-W>m", require("mini.misc").zoom, { desc = "maximize current window" })
    vim.keymap.set("n", "<C-W><C-M>", require("mini.misc").zoom, { desc = "maximize current window" })
  end,
})

table.insert(plugins, {
  name = "mini.sessions",
  setup = function() end,
  config = function()
    require("mini.sessions").setup()
    vim.api.nvim_create_user_command("SessionStart", function()
      require("mini.sessions").write("Session.vim")
    end, { desc = "start new local session" })
  end,
})

table.insert(plugins, {
  name = "clever-f.vim",
  setup = function()
    vim.g.clever_f_across_no_line = 1
    vim.g.clever_f_ignore_case = 0
    vim.g.clever_f_smart_case = 0
    vim.cmd([[highlight CleverFTargets cterm=bold ctermfg=9 gui=bold guifg=Red]])
    vim.g.clever_f_mark_char_color = "CleverFTargets"
    vim.g.clever_f_mark_direct = 1
    vim.cmd([[
      map ; <Plug>(clever-f-repeat-forward)
      map , <Plug>(clever-f-repeat-back)
    ]])
  end,
  config = function() end,
})
