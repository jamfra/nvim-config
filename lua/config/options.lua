-- Editor options. Kept small on purpose; add to it as needs come up.
local opt = vim.opt

-- Look of the buffer ---------------------------------------------------------

-- Hybrid line numbers: relative everywhere, real number on the cursor line
opt.number = true
opt.relativenumber = true
opt.cursorline = true

opt.wrap = false
opt.scrolloff = 10
opt.sidescrolloff = 8

-- Always reserve the sign column so text doesn't shift when git/diagnostic signs appear
opt.signcolumn = "yes"

-- Maximize vertical space: no command line row, one global statusline
opt.cmdheight = 0
opt.laststatus = 3

-- Rounded borders on every floating window
opt.winborder = "rounded"

-- Popup menu: at most 10 rows, slightly see-through
opt.pumheight = 10
opt.pumblend = 10

-- Briefly flash the matching bracket when typing a closing one (tenths of a second)
opt.showmatch = true
opt.matchtime = 2

-- Show the file name in the terminal tab/window title
opt.title = true

-- Diagonal fill in empty diff areas
opt.fillchars:append({ diff = "╱" })

-- Search, files, undo -------------------------------------------------------

-- Case-insensitive search until a capital letter is typed
opt.ignorecase = true
opt.smartcase = true

-- :find searches subfolders
opt.path:append("**")

-- : command-line completion
opt.wildmode = "longest:full,full"
opt.wildignore:append({ "*/node_modules/*", "*.o", "*.obj", "*.pyc", "*.class", "*.jar" })

-- No swap or backup files; persistent undo instead (directory is created automatically)
opt.swapfile = false
opt.writebackup = false
opt.undofile = true
opt.undodir = vim.fn.stdpath("cache") .. "/undodir"

-- Snappier timing: faster CursorHold, key sequences resolve without lag
opt.updatetime = 300
opt.timeoutlen = 500
opt.ttimeoutlen = 0

-- Editing ----------------------------------------------------------------------

opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2

opt.splitright = true
opt.splitbelow = true

opt.clipboard = "unnamedplus"

-- Filetypes -------------------------------------------------------------------

-- Neovim doesn't detect .mdx on its own (needed for formatting; highlighted as markdown)
vim.filetype.add({ extension = { mdx = "mdx" } })
