-- conform.nvim: format on save, falling back to the LSP when no formatter is set.
-- :ToggleFormatter (config/commands.lua) turns it off/on per buffer.
vim.pack.add({ "https://github.com/stevearc/conform.nvim" })

-- oxfmt first, then prettierd, then prettier: whichever is available first
local web = { "oxfmt", "prettierd", "prettier", stop_after_first = true }

-- Config files that mean "this project uses oxfmt"
local oxfmt_configs = { ".oxfmtrc.json", ".oxfmtrc.jsonc", "oxfmt.config.ts", "oxfmt.config.mts" }
local vite_configs = { "vite.config.ts", "vite.config.js", "vite.config.mts", "vite.config.mjs" }

local function has_oxfmt_config(dir)
  if vim.fs.find(oxfmt_configs, { upward = true, path = dir })[1] then
    return true
  end
  -- Vite+ keeps formatter settings under `fmt` in vite.config.*; plain Vite doesn't
  local vite = vim.fs.find(vite_configs, { upward = true, path = dir })[1]
  if vite then
    local ok, lines = pcall(vim.fn.readfile, vite)
    return ok and table.concat(lines, "\n"):find("[%s,{]fmt%s*:") ~= nil
  end
  return false
end

require("conform").setup({
  formatters_by_ft = {
    javascript = web,
    typescript = web,
    javascriptreact = web,
    typescriptreact = web,
    json = web,
    css = web,
    scss = web,
    less = web,
    html = web,
    markdown = web,
    mdx = web,
    yaml = web,
    lua = { "stylua" },
    sh = { "shfmt" },
    kotlin = { "ktlint" },
    fish = { "fish_indent" },
  },
  formatters = {
    -- Only use oxfmt in projects configured for it, so prettier projects keep prettier
    oxfmt = {
      condition = function(_, ctx)
        return has_oxfmt_config(ctx.dirname)
      end,
    },
  },
  format_on_save = function(buf)
    if vim.b[buf].disable_autoformat then
      return
    end
    return { timeout_ms = 1000, lsp_format = "fallback" }
  end,
})
