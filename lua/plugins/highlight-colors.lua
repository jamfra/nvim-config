-- Paints color codes (hex, rgb, hsl, ANSI, CSS variables) with their color as background.
vim.pack.add({ "https://github.com/brenoprata10/nvim-highlight-colors" })

require("nvim-highlight-colors").setup({
  render = "background",
  enable_hex = true,
  enable_short_hex = true,
  enable_rgb = true,
  enable_hsl = true,
  enable_ansi = true,
  enable_var_usage = true, -- CSS variables: var(--my-color)
  enable_named_colors = false, -- don't paint plain words like "red"
  enable_tailwind = false,
})

-- Neovim's LSP paints document colors too; turn that off so colors aren't painted twice
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_no_lsp_document_color", { clear = true }),
  callback = function(ev)
    vim.lsp.document_color.enable(false, { bufnr = ev.buf })
  end,
})
