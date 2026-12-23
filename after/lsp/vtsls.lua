-- TypeScript / JavaScript (vtsls). Merged over nvim-lspconfig's defaults.
local lang = {
  updateImportsOnFileMove = { enabled = "always" },
  suggest = { completeFunctionCalls = true },
  inlayHints = {
    enumMemberValues = { enabled = true },
    functionLikeReturnTypes = { enabled = true },
    parameterNames = { enabled = "literals" },
    parameterTypes = { enabled = true },
    propertyDeclarationTypes = { enabled = true },
    variableTypes = { enabled = false },
  },
}

return {
  settings = {
    complete_function_calls = true,
    vtsls = {
      autoUseWorkspaceTsdk = true, -- the project's own TypeScript, not the bundled one
      enableMoveToFileCodeAction = true,
      experimental = {
        maxInlayHintLength = 30,
        completion = {
          enableServerSideFuzzyMatch = true,
        },
      },
    },
    typescript = lang,
    javascript = lang,
  },
}
