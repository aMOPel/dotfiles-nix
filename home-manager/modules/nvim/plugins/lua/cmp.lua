plugins = g.plugins

table.insert(plugins, {
  name = "blink.cmp",
  setup = function() end,
  config = function()
    require("blink.cmp").setup({
      keymap = {
        preset = "none",
        ["<C-p>"] = { "select_prev", "fallback_to_mappings" },
        ["<C-n>"] = { "select_next", "fallback_to_mappings" },

        ["<Tab>"] = { "accept", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "snippet_backward", "fallback" },

        ["<C-z>"] = { "show_documentation", "hide_documentation", "fallback" },
        ["<C-s>"] = { "show_signature", "hide_signature", "fallback" },

        ["<C-b>"] = { "scroll_signature_up", "scroll_documentation_up", "fallback" },
        ["<C-f>"] = { "scroll_signature_down", "scroll_documentation_down", "fallback" },
      },
      completion = {
        keyword = { range = "full" }, -- use text ahead of cursor for completion
        documentation = { auto_show = false },
        accept = { auto_brackets = { enabled = true } },
        list = { selection = { preselect = false, auto_insert = true } },
        ghost_text = { enabled = true },
        menu = {
          -- nvim-cmp style menu
          draw = {
            columns = {
              { "label", "label_description", gap = 1 },
              { "kind_icon", "kind", gap = 1 },
              { "source_name" },
            },
          },
        },
      },
      signature = {
        enabled = true,
        window = { show_documentation = false },
      },
      cmdline = {
        keymap = {
          preset = "none",
          ["<C-n>"] = { "select_next", "fallback" },
          ["<C-p>"] = { "select_prev", "fallback" },
        },
        completion = {
          list = { selection = { preselect = false, auto_insert = true } },
          menu = { auto_show = true },
        },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer", "ripgrep" },
        providers = {
          lsp = {
            score_offset = 5,
          },
          ripgrep = {
            module = "blink-ripgrep",
            name = "Ripgrep",
            async = true,
            opts = {},
            max_items = 5,
          },
        },
      },
    })
  end,
})
