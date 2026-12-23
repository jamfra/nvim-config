-- snacks.nvim: a collection of small modules. Only the ones listed here are on;
-- later steps enable more (picker, lazygit, ...).
vim.pack.add({ "https://github.com/folke/snacks.nvim" })

-- Lazygit's own config lives outside the Neovim config; snacks loads it together
-- with its generated theme file
if not vim.env.LG_CONFIG_FILE then
  vim.env.LG_CONFIG_FILE = vim.fn.expand("~/.config/lazygit/config.yml")
end

require("snacks").setup({
  notifier = { enabled = true }, -- vim.notify shows as floating notifications
  indent = { enabled = true }, -- indent guides and current scope
  statuscolumn = { enabled = true }, -- signs, line numbers, folds in the left column
  words = { enabled = true }, -- highlight the word under the cursor (needs an LSP)
  scroll = { enabled = false }, -- no smooth scrolling: keep it instant
  explorer = { enabled = true }, -- file explorer sidebar; also replaces netrw
  picker = {
    enabled = true, -- fuzzy finder; also handles vim.ui.select
    sources = {
      explorer = {
        auto_close = true, -- close after opening a file
        layout = { layout = { position = "right" } },
      },
    },
  },
  lazygit = {
    configure = true, -- sync the theme with the colorscheme
    config = {
      -- The edit commands come from ~/.config/lazygit/config.yml, not a preset.
      -- Don't suspend lazygit while they run, so it stays up until we close it.
      os = { editPreset = "", editInTerminal = false },
    },
    theme = {
      activeBorderColor = { fg = "WarningMsg", bold = true },
    },
  },
})

local map = vim.keymap.set
map({ "n", "t" }, "]]", function() Snacks.words.jump(vim.v.count1) end, { desc = "Next reference" })
map({ "n", "t" }, "[[", function() Snacks.words.jump(-vim.v.count1) end, { desc = "Previous reference" })

-- Explorer
map("n", "<C-n>", function() Snacks.explorer() end, { desc = "File explorer" })

-- Picker
map("n", ";f", function() Snacks.picker.files({ hidden = true }) end, { desc = "Find files" })
map("n", ";r", function() Snacks.picker.grep({ hidden = true }) end, { desc = "Live grep" })
map("n", ";;", function() Snacks.picker.resume() end, { desc = "Resume last picker" })
map("n", "\\\\", function() Snacks.picker.buffers({ jump = { reuse_win = true } }) end, { desc = "Buffers" })
map("n", ";e", function() Snacks.picker.diagnostics() end, { desc = "Diagnostics" })
map("n", ";n", function() Snacks.picker.notifications() end, { desc = "Notification history" })
map("n", ";h", function() Snacks.picker.git_diff() end, { desc = "Git hunks" })

-- Lazygit
map("n", ";g", function() require("utils.lazygit").open() end, { desc = "Lazygit" })
