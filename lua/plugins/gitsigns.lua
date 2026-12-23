-- gitsigns.nvim: git signs, blame, and staging. Defaults.
vim.pack.add({ "https://github.com/lewis6991/gitsigns.nvim" })

local gitsigns = require("gitsigns")
gitsigns.setup()

-- Open the file as of the commit that last touched the current line, in a new
-- tab, with the cursor on that line as it was then
local function open_line_commit()
  local file = vim.api.nvim_buf_get_name(0)
  local root = vim.fs.root(file, ".git")
  if file == "" or not root then
    vim.notify("Not a file in a git repository", vim.log.levels.WARN)
    return
  end
  local line = vim.fn.line(".")
  local blame = vim.system(
    { "git", "blame", "--porcelain", "-L", line .. "," .. line, "--", file },
    { cwd = root, text = true }
  ):wait()
  if blame.code ~= 0 then
    vim.notify("git blame failed: " .. vim.trim(blame.stderr), vim.log.levels.WARN)
    return
  end

  local sha, orig_line = blame.stdout:match("^(%x+) (%d+)")
  local path = blame.stdout:match("\nfilename ([^\n]+)") -- the path at that commit
  if not sha or sha:match("^0+$") then
    vim.notify("This line isn't committed yet", vim.log.levels.INFO)
    return
  end

  local show = vim.system({ "git", "show", sha .. ":" .. path }, { cwd = root, text = true }):wait()
  if show.code ~= 0 then
    vim.notify("git show failed: " .. vim.trim(show.stderr), vim.log.levels.WARN)
    return
  end

  vim.cmd.tabnew()
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(show.stdout, "\n", { plain = true, trimempty = true }))
  vim.api.nvim_buf_set_name(buf, sha:sub(1, 8) .. ":" .. path)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = vim.filetype.match({ filename = path, buf = buf }) or ""
  vim.api.nvim_win_set_cursor(0, { tonumber(orig_line), 0 })
  vim.cmd("normal! zz")
end

-- Stage the buffer; if nothing is left to stage, unstage it instead
local function stage_or_unstage_buffer()
  local hunks = gitsigns.get_hunks() or {}
  if #hunks > 0 then
    gitsigns.stage_buffer()
  else
    gitsigns.reset_buffer_index()
  end
end

local map = vim.keymap.set
map("n", "<leader>gb", gitsigns.blame_line, { desc = "Blame line" })
map("n", "<leader>gB", gitsigns.blame, { desc = "Blame buffer" })
map("n", "<leader>go", open_line_commit, { desc = "Open file at line's last commit" })
map("n", "<leader>gs", stage_or_unstage_buffer, { desc = "Stage / unstage buffer" })
-- On an unstaged hunk this stages it; on a staged hunk it unstages it
map({ "n", "x" }, "<leader>gh", function()
  if vim.fn.mode():match("[vV]") then
    gitsigns.stage_hunk({ vim.fn.line("v"), vim.fn.line(".") })
  else
    gitsigns.stage_hunk()
  end
end, { desc = "Stage / unstage hunk" })
