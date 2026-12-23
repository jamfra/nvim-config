-- codediff.nvim: side-by-side diffs and history, for reviewing large change sets
-- (e.g. after an agent has edited many files). Its diff library downloads on first use.
vim.pack.add({ "https://github.com/esmuellert/codediff.nvim" })

require("codediff").setup({
  diff = {
    compact = true, -- only changes plus context (toggle with gc)
    compact_context_lines = 8,
    compact_sync_folds = true, -- open/close folds in both panes together
  },
  explorer = {
    view_mode = "tree",
    width = 50,
    auto_open_on_cursor = true, -- open the file under the cursor as you move
    line_stats = { enabled = true }, -- +/- line counts per file
  },
})

local map = vim.keymap.set

map("n", "<leader>dv", function()
  if require("codediff").get_session() then
    vim.cmd.tabclose() -- each CodeDiff view lives in its own tab
  else
    vim.cmd("CodeDiff")
  end
end, { desc = "Toggle diff view" })

map("n", "<leader>dh", "<cmd>CodeDiff history %<CR>", { desc = "File history" })
map("n", "<leader>dH", "<cmd>CodeDiff history<CR>", { desc = "Repo history" })
