-- Cursor-like configuration for Neovim
-- This file contains configurations that make Neovim behave more like Cursor

local M = {}

-- Enhanced completion settings for Cursor-like experience
M.setup_completion = function()
  local cmp = require("cmp")
  
  -- Better completion behavior
  vim.opt.completeopt = { "menu", "menuone", "noselect" }
  vim.opt.shortmess:append("c")
  
  -- Enhanced completion UI with ghost text
  cmp.setup({
    experimental = {
      ghost_text = true,
    },
    performance = {
      debounce = 60,
      throttle = 30,
      fetching_timeout = 500,
    },
  })
end

-- Multi-cursor configuration
M.setup_multicursor = function()
  vim.g.VM_maps = {
    ['Find Under'] = '<C-n>',
    ['Find Subword Under'] = '<C-n>',
    ['Add Cursor Down'] = '<C-d>',
    ['Add Cursor Up'] = '<C-u>',
    ['Select All'] = '<C-A>',
    ['Start Regex Search'] = '<C-/>',
    ['Add Cursor At Pos'] = '<C-;>',
    ['Visual Regex'] = '<C-/>',
    ['Visual All'] = '<C-A>',
    ['Visual Add'] = '<C-A>',
    ['Visual Find'] = '<C-/>',
    ['Visual Cursors'] = '<C-A>',
  }
  
  vim.g.VM_mouse_mappings = 1
  vim.g.VM_default_mappings = 0
end

-- Enhanced search and replace
M.setup_search_replace = function()
  -- Better search highlighting
  vim.opt.hlsearch = true
  vim.opt.incsearch = true
  
  -- Search case sensitivity
  vim.opt.ignorecase = true
  vim.opt.smartcase = true
end

-- File explorer enhancements
M.setup_file_explorer = function()
  -- Auto-open file explorer on startup
  vim.api.nvim_create_autocmd({ "VimEnter" }, {
    callback = function()
      if vim.fn.argc() == 0 then
        vim.cmd("Neotree")
      end
    end,
  })
  
  -- Auto-close file explorer when opening files
  vim.api.nvim_create_autocmd({ "BufEnter" }, {
    callback = function()
      if vim.bo.filetype == "neo-tree" then
        vim.cmd("wincmd p")
      end
    end,
  })
end

-- Enhanced AI workflow
M.setup_ai_workflow = function()
  -- Better AI chat integration for Avante
  vim.api.nvim_create_autocmd({ "FileType" }, {
    pattern = "Avante",
    callback = function()
      vim.opt_local.number = false
      vim.opt_local.relativenumber = false
    end,
  })
end

-- Modern editor behaviors
M.setup_modern_behaviors = function()
  -- Better window management
  vim.opt.splitbelow = true
  vim.opt.splitright = true
  
  -- Enhanced scrolling
  vim.opt.scrolloff = 8
  vim.opt.sidescrolloff = 8
  
  -- Better tab behavior
  vim.opt.tabstop = 2
  vim.opt.shiftwidth = 2
  vim.opt.expandtab = true
  vim.opt.smarttab = true
  
  -- Line numbers
  vim.opt.number = true
  vim.opt.relativenumber = true
  
  -- Better cursor behavior
  vim.opt.cursorline = true
  vim.opt.cursorcolumn = false
  
  -- Enhanced visual feedback
  vim.opt.showmatch = true
  vim.opt.matchtime = 1
end

-- Initialize all Cursor-like features
M.setup = function()
  M.setup_completion()
  M.setup_multicursor()
  M.setup_search_replace()
  M.setup_file_explorer()
  M.setup_ai_workflow()
  M.setup_modern_behaviors()
end

return M
