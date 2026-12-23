-- How diagnostics look.
local icons = require("utils.icons").diagnostics
local S = vim.diagnostic.severity

vim.diagnostic.config({
  underline = true,
  update_in_insert = false, -- wait until leaving insert mode
  severity_sort = true, -- the worst diagnostic wins the gutter and shows first
  virtual_text = {
    prefix = "●",
    -- Show the source only when several are reporting in this buffer. Built-in
    -- "if_many" counts per server, so it can't see that ts and oxc both report.
    source = false,
    format = function(d)
      local sources = {}
      for _, other in ipairs(vim.diagnostic.get(d.bufnr)) do
        if other.source then
          sources[other.source] = true
        end
      end
      if d.source and vim.tbl_count(sources) > 1 then
        return ("%s: %s"):format(d.source, d.message)
      end
      return d.message
    end,
  },
  signs = {
    text = {
      [S.ERROR] = icons.Error,
      [S.WARN] = icons.Warn,
      [S.INFO] = icons.Info,
      [S.HINT] = icons.Hint,
    },
  },
})

-- Each server's inline text is drawn when that server reports, so a source that
-- arrives later wouldn't add prefixes to the others. Redraw all of them on change.
vim.api.nvim_create_autocmd("DiagnosticChanged", {
  group = vim.api.nvim_create_augroup("user_diagnostic_sources", { clear = true }),
  callback = function(ev)
    if vim.api.nvim_buf_is_valid(ev.buf) then
      vim.diagnostic.show(nil, ev.buf)
    end
  end,
})
