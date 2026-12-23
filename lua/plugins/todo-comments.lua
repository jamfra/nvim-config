-- Highlights TODO, FIXME, HACK, NOTE, ... in comments. Defaults.
vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim", -- required by todo-comments
  "https://github.com/folke/todo-comments.nvim",
})

require("todo-comments").setup()
