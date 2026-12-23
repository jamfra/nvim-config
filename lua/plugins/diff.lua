-- mini.diff: inline diff overlay only. Gutter signs come from gitsigns.
vim.pack.add({ "https://github.com/nvim-mini/mini.diff" })

require("mini.diff").setup({
  view = {
    style = "sign",
    -- Empty sign text places no sign, so mini.diff draws nothing in the gutter
    signs = { add = "", change = "", delete = "" },
    -- The empty marks still exist, and snacks' statuscolumn draws the
    -- highest-priority git mark per line; stay below gitsigns (6) so it wins
    priority = 0,
  },
  mappings = {
    goto_prev = "[c",
    goto_next = "]c",
  },
  options = {
    -- 0 = keep whole hunks, the way `git diff` shows them (the default 60
    -- splits larger hunks into smaller line-level pieces)
    linematch = 0,
  },
})

vim.keymap.set("n", "<leader>gd", function()
  MiniDiff.toggle_overlay(0)
end, { desc = "Toggle diff overlay" })
