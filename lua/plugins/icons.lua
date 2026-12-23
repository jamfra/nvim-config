-- One icon source for every plugin. mock_nvim_web_devicons() makes plugins that
-- expect nvim-web-devicons get their icons from mini.icons instead.
vim.pack.add({ "https://github.com/nvim-mini/mini.icons" })

require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()
