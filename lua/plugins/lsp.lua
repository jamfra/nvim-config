-- Language servers. Mason installs the binaries, nvim-lspconfig supplies default
-- configs (cmd, filetypes, root markers), vim.lsp.enable turns them on.
vim.pack.add({
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
  "https://github.com/neovim/nvim-lspconfig",
})

-- Mason first: it puts its bin/ folder on PATH so servers can be found
require("mason").setup()

-- Install missing tools on start; never auto-update (update by hand with :MasonToolsUpdate)
require("mason-tool-installer").setup({
  ensure_installed = {
    -- Servers
    "lua-language-server",
    "vtsls",
    "eslint-lsp",
    "oxlint",
    "tailwindcss-language-server",
    "css-lsp",
    "rust-analyzer",
    "copilot-language-server",
    "kotlin-lsp",
    -- Formatters
    "prettier",
    "prettierd",
    "oxfmt",
    "stylua",
    "shfmt",
    "ktlint",
  },
  auto_update = false,
  run_on_start = true,
})

-- Every server: blink.cmp's completion capabilities, plus file rename
-- notifications (used by Snacks' explorer and rename_file). completion.lua loads before this file.
vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities({
    workspace = {
      fileOperations = {
        didRename = true,
        willRename = true,
      },
    },
  }),
})

vim.lsp.enable({
  "eslint",
  "oxlint",
  "lua_ls",
  "cssls",
  "vtsls",
  "tailwindcss",
  "rust_analyzer",
  "kotlin_lsp",
})

-- Keymaps ---------------------------------------------------------------------

-- TypeScript: jump to the real source (skipping .d.ts files) via vtsls
local function goto_source_definition(client, buf)
  local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
  client:exec_cmd({
    title = "Go to source definition",
    command = "typescript.goToSourceDefinition",
    arguments = { params.textDocument.uri, params.position },
  }, { bufnr = buf }, function(err, result)
    if err or not result or vim.tbl_isempty(result) then
      vim.notify("No source definition found", vim.log.levels.WARN)
      return
    end
    if #result == 1 then
      vim.lsp.util.show_document(result[1], client.offset_encoding, { focus = true })
    else
      vim.fn.setqflist({}, " ", {
        title = "Source definitions",
        items = vim.lsp.util.locations_to_items(result, client.offset_encoding),
      })
      Snacks.picker.qflist()
    end
  end)
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp_keymaps", { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    local function map(mode, lhs, rhs, desc, opts)
      vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", { buffer = buf, desc = desc }, opts or {}))
    end

    -- Navigation, through the picker
    map("n", "gd", function() Snacks.picker.lsp_definitions() end, "Go to definition")
    map("n", "gD", function() Snacks.picker.lsp_declarations() end, "Go to declaration")
    map("n", "gy", function() Snacks.picker.lsp_type_definitions() end, "Go to type definition")
    -- nowait: don't pause for Neovim's built-in grn/gra/grr/... mappings
    map("n", "gr", function() Snacks.picker.lsp_references() end, "References", { nowait = true })
    map("n", "gI", function()
      -- Look up vtsls at call time: other servers (eslint, oxlint) attach to the same buffer
      local vtsls = vim.lsp.get_clients({ bufnr = buf, name = "vtsls" })[1]
      if vtsls then
        goto_source_definition(vtsls, buf)
      else
        Snacks.picker.lsp_implementations()
      end
    end, "Go to source definition / implementation")
    map("n", ";c", function() Snacks.picker.lsp_incoming_calls() end, "Incoming calls")

    -- Docs
    map("n", "K", function() vim.lsp.buf.hover() end, "Hover docs")
    map("n", "gK", function() vim.lsp.buf.signature_help() end, "Signature help")
    map("i", "<C-k>", function() vim.lsp.buf.signature_help() end, "Signature help")

    -- Code
    map({ "n", "x" }, "ga", vim.lsp.buf.code_action, "Code action")
    map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
    map("n", "<leader>cR", function() Snacks.rename.rename_file() end, "Rename file (updates imports)")
    map("n", "<leader>cl", "<cmd>checkhealth vim.lsp<CR>", "LSP info")
  end,
})

-- Not tied to an LSP client: diagnostics can come from any source, and conform
-- formats buffers that have no language server too
vim.keymap.set("n", "<C-j>", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })

vim.keymap.set({ "n", "x" }, "<leader>f", function()
  require("conform").format({ timeout_ms = 1000, lsp_format = "fallback" })
end, { desc = "Format" })
