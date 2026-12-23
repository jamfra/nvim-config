-- User commands.

-- Turn format-on-save off or back on for the current buffer
vim.api.nvim_create_user_command("ToggleFormatter", function()
  local off = not vim.b.disable_autoformat
  vim.b.disable_autoformat = off
  vim.notify("Format on save " .. (off and "disabled" or "enabled") .. " for this buffer")
end, { desc = "Toggle format on save for the current buffer" })
