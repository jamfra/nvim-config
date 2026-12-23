-- Lua (lua_ls). Merged over nvim-lspconfig's defaults.
return {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = {
        checkThirdParty = false,
        -- Know the Neovim runtime (vim.*, vim.api, vim.uv, ...)
        library = {
          vim.env.VIMRUNTIME,
          "${3rd}/luv/library",
        },
      },
      hint = {
        enable = true,
        paramType = true,
        setType = false,
        paramName = "Disable",
        semicolon = "Disable",
        arrayIndex = "Disable",
      },
      diagnostics = {
        -- Noisy checks
        disable = { "missing-fields", "trailing-space", "incomplete-signature-doc" },
      },
    },
  },
}
