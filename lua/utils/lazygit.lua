-- Lazygit in a snacks.nvim float, with `e` opening files back in the window
-- lazygit was launched from. The edit command lives in ~/.config/lazygit/config.yml:
--   1. --remote-send: focus_origin() focuses the launch window
--   2. --remote:      opens the file there
--   3. --remote-send: close() quits lazygit with `q` (last, so it can't cut the command short)
-- If step 2 fails, lazygit stays open so its error stays visible.
local M = {}

local origin_win ---@type integer?
local lazygit_win ---@type snacks.win?

function M.open()
  origin_win = vim.api.nvim_get_current_win()
  lazygit_win = Snacks.lazygit()
end

function M.focus_origin()
  if origin_win and vim.api.nvim_win_is_valid(origin_win) then
    vim.api.nvim_set_current_win(origin_win)
  else
    vim.cmd.wincmd("p")
  end
end

---@param line? integer line to put the cursor on
function M.close(line)
  -- --remote jumps to a split that already shows the file; bring it to the launch window
  local buf = vim.api.nvim_get_current_buf()
  if origin_win and vim.api.nvim_win_is_valid(origin_win) and vim.api.nvim_get_current_win() ~= origin_win then
    vim.api.nvim_win_set_buf(origin_win, buf)
    vim.api.nvim_set_current_win(origin_win)
  end
  if line then
    pcall(vim.api.nvim_win_set_cursor, 0, { line, 0 })
  end
  -- Quit lazygit with its own `q` so it exits cleanly. Killing it (closing the
  -- window) exits with -1, which snacks reports as an error.
  local win = lazygit_win
  lazygit_win = nil
  if not (win and win.buf and vim.api.nvim_buf_is_valid(win.buf)) then
    return
  end
  local chan = vim.bo[win.buf].channel
  if chan and chan > 0 then
    pcall(vim.api.nvim_chan_send, chan, "q")
  end
  -- Fallback if lazygit didn't quit (e.g. a popup swallowed the `q`)
  vim.defer_fn(function()
    if win:valid() then
      win:close()
    end
  end, 2000)
end

return M
