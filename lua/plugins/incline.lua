-- Filename tag in the top-right corner of each window. With one global
-- statusline (laststatus = 3), this is how each split says which file it holds.
vim.pack.add({ "https://github.com/b0o/incline.nvim" })

require("incline").setup({
  window = {
    placement = { horizontal = "right", vertical = "top" },
  },
  hide = {
    cursorline = true, -- hide when the cursor reaches the tag's line
  },
  render = function(props)
    local path = vim.api.nvim_buf_get_name(props.buf)
    local name = path == "" and "[No Name]" or vim.fn.fnamemodify(path, ":t")
    local icon, icon_hl = MiniIcons.get("file", name)

    return {
      vim.bo[props.buf].modified and { "[+] ", group = "WarningMsg" } or "",
      path ~= "" and { icon .. " ", group = icon_hl } or "",
      { name, gui = props.focused and "bold" or "none" },
    }
  end,
})
