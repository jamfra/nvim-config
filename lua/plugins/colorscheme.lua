vim.pack.add({ "https://github.com/craftzdog/solarized-osaka.nvim" })

require("solarized-osaka").setup({
  transparent = true,
  terminal_colors = true,
  styles = {
    comments = { italic = true },
    keywords = { italic = true },
  },
})

vim.cmd.colorscheme("solarized-osaka")
