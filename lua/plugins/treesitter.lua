-- nvim-treesitter (main branch): installs parsers; highlighting and indent are
-- started per buffer by the FileType autocmd below.

-- Keep parsers in sync with the plugin version: run :TSUpdate whenever vim.pack
-- installs or updates nvim-treesitter. Must be defined before vim.pack.add().
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("user_treesitter_update", { clear = true }),
  callback = function(ev)
    local data = ev.data
    if data.spec.name == "nvim-treesitter" and (data.kind == "install" or data.kind == "update") then
      if not data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})

vim.pack.add({
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
})

local parsers = {
  "astro", "bash", "c", "cmake", "cpp", "css", "diff", "fish", "gitignore", "go",
  "graphql", "html", "http", "java", "javascript", "jsdoc", "json", "kotlin", "lua", "luadoc",
  "luap", "markdown", "markdown_inline", "php", "printf", "python", "query", "regex",
  "rust", "scss", "sql", "svelte", "toml", "tsx", "typescript", "vim", "vimdoc",
  "xml", "yaml",
}

-- Installs any that are missing (async; already-installed parsers are skipped)
require("nvim-treesitter").install(parsers)

-- .mdx has no parser of its own; highlight it as markdown
vim.treesitter.language.register("markdown", "mdx")

-- Start highlighting and treesitter indent for any filetype that has a parser
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_treesitter_start", { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
    if not lang or not vim.treesitter.language.add(lang) then
      return
    end
    vim.treesitter.start(ev.buf, lang)
    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})
