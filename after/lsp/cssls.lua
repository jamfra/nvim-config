-- CSS / SCSS / Less (cssls). Merged over nvim-lspconfig's defaults.
local lint = { lint = { emptyRules = "ignore" } }

return {
  settings = {
    css = lint,
    scss = lint,
    less = lint,
  },
}
