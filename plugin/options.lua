local opt = vim.opt
local g = vim.g

-- ============================================================================
-- BASIC OPTIONS
-- ============================================================================
opt.number = true
opt.relativenumber = true
opt.cursorline = true

opt.splitbelow = true
opt.splitright = true

opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smarttab = true

opt.wrap = false
opt.linebreak = true

-- Search settings
opt.smartcase = true
opt.ignorecase = true
opt.hlsearch = true
opt.incsearch = true

-- Clipboard
opt.clipboard = "unnamedplus"

-- Better completion
opt.completeopt = { "menu", "menuone", "noselect" }
opt.shortmess:append("c")

-- Folding (for UFO)
opt.foldcolumn = "0"
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- Other preferences
opt.signcolumn = "yes"
opt.swapfile = false
opt.undofile = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.more = false
opt.formatoptions:remove("o") -- Don't have `o` add a comment

-- Show matching brackets
opt.showmatch = true
opt.matchtime = 1

-- Incremental command
opt.inccommand = "split"

-- Snippets path
g.vscode_snippets_path = vim.fn.stdpath "config" .. "/snippets"
g.dadbod_manage_dbext = true

