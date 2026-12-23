-- General keymaps. Plugin-specific keymaps live alongside their plugin in lua/plugins/.
local map = vim.keymap.set

-- Clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Ctrl-c leaves insert mode like Esc (plain Ctrl-c skips InsertLeave events)
map("i", "<C-c>", "<Esc>", { desc = "Leave insert mode" })

-- Quickfix: Option-j / Option-k (kitty sends ∆ and ˚ for them on macOS)
map("n", "∆", "<cmd>cnext<CR>", { desc = "Next quickfix entry" })
map("n", "˚", "<cmd>cprev<CR>", { desc = "Previous quickfix entry" })

-- Registers: delete/change/paste without clobbering the yank register ---------

map({ "n", "x" }, "x", '"_x', { desc = "Delete char without copying" })
map({ "n", "x" }, "<leader>d", '"_d', { desc = "Delete without copying" })
map({ "n", "x" }, "<leader>c", '"_c', { desc = "Change without copying" })
map("x", "<leader>p", '"_dP', { desc = "Paste over selection, keep yank" })

-- Delete the word backwards without copying
map("n", "dw", 'vb"_d', { desc = "Delete word backwards without copying" })

-- Numbers -----------------------------------------------------------------------

map({ "n", "x" }, "+", "<C-a>", { desc = "Increment number" })
map({ "n", "x" }, "-", "<C-x>", { desc = "Decrement number" })

-- Tabs --------------------------------------------------------------------------

map("n", "te", "<cmd>tabedit<CR>", { desc = "New tab" })
map("n", "<leader>x", function()
  if vim.fn.tabpagenr("$") == 1 then
    vim.notify("Only one tab open", vim.log.levels.INFO)
  else
    vim.cmd.tabclose()
  end
end, { desc = "Close tab" })
map("n", "<Tab>", "<cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<S-Tab>", "<cmd>tabprevious<CR>", { desc = "Previous tab" })

-- Windows -----------------------------------------------------------------------

map("n", "ss", "<cmd>split<CR>", { desc = "Split horizontally" })
map("n", "sv", "<cmd>vsplit<CR>", { desc = "Split vertically" })
map("n", "sh", "<C-w>h", { desc = "Window left" })
map("n", "sj", "<C-w>j", { desc = "Window down" })
map("n", "sk", "<C-w>k", { desc = "Window up" })
map("n", "sl", "<C-w>l", { desc = "Window right" })

-- Jump list: <C-i> shares a key code with <Tab> in many terminals
map("n", "<C-m>", "<C-i>", { desc = "Jump forward" })

-- Open a line below/above without continuing a comment
map("n", "<leader>o", "o<Esc>^Da", { desc = "Open line below (no comment)" })
map("n", "<leader>O", "O<Esc>^Da", { desc = "Open line above (no comment)" })

-- Buffers -----------------------------------------------------------------------

-- Close every buffer not shown in a window, keeping any with unsaved changes
map("n", "<leader>bd", function()
  local closed = 0
  for _, buf in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    if #buf.windows == 0 and buf.changed == 0 then
      if pcall(vim.api.nvim_buf_delete, buf.bufnr, {}) then
        closed = closed + 1
      end
    end
  end
  vim.notify(("Closed %d hidden buffer%s"):format(closed, closed == 1 and "" or "s"))
end, { desc = "Close hidden buffers (keeps unsaved)" })

-- Copy paths for agents -----------------------------------------------------------

-- Copy the current file's path with #L<line>, so an agent can find the exact line
---@param modifier string fnamemodify() modifier: ":." relative to cwd, ":p" absolute
local function copy_path(modifier)
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    vim.notify("Buffer has no file", vim.log.levels.WARN)
    return
  end
  local text = ("%s#L%d"):format(vim.fn.fnamemodify(name, modifier), vim.fn.line("."))
  vim.fn.setreg("+", text)
  vim.notify("Copied " .. text)
end

map("n", "<leader>yf", function() copy_path(":.") end, { desc = "Copy relative path#Lline" })
map("n", "<leader>yp", function() copy_path(":p") end, { desc = "Copy absolute path#Lline" })
