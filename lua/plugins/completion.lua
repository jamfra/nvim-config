-- blink.cmp: completion menu. Version ^1 uses tagged releases, so a prebuilt
-- fuzzy-matcher binary is downloaded instead of built.
vim.pack.add({
  { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("^1") },
})

require("blink.cmp").setup({
  keymap = { preset = "default" }, -- Ctrl-y accepts, Enter inserts a new line

  appearance = {
    kind_icons = require("utils.icons").kinds,
  },

  completion = {
    accept = { auto_brackets = { enabled = true } },
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
    menu = {
      draw = { treesitter = { "lsp" } }, -- colorize LSP items with Treesitter
    },
    -- Off: Copilot shows inline suggestions, and two ghost texts would clash
    ghost_text = { enabled = false },
  },

  cmdline = {
    completion = {
      -- Open by itself for : commands only (not / or ? searches)
      menu = {
        auto_show = function()
          return vim.fn.getcmdtype() == ":"
        end,
      },
      list = { selection = { preselect = false } },
    },
  },
})
