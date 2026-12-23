-- Leader keys must be set before any mappings (or plugins) are defined.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Experimental redesigned message/cmdline UI (Neovim 0.12+). Messages appear in a
-- small floating window that fades out, which suits cmdheight = 0.
-- Remove this line to go back to the legacy message display. See :help ui2
require("vim._core.ui2").enable({ msg = { targets = "msg" } })

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.commands")
require("config.diagnostics")
require("config.plugins")

-- Custom UI pieces (after plugins, so the colorscheme palette is available)
require("utils.tabline").setup()
