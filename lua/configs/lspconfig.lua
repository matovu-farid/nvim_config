-- Use NvChad's built-in LSP configuration
require("nvchad.configs.lspconfig").defaults()

-- Enable LSP servers
local servers = { "html", "cssls", "lua_ls", "rust_analyzer" }
vim.lsp.enable(servers)

-- Additional Lua LSP configuration for Neovim development
-- This will be handled by NvChad's LSP system
local M = {}

M.lua_ls = function()
  return {
    settings = {
      Lua = {
        diagnostics = {
          globals = { "vim" },
        },
        workspace = {
          library = {
            vim.fn.expand "$VIMRUNTIME/lua",
            vim.fn.expand "$VIMRUNTIME/lua/vim/lsp",
            vim.fn.stdpath "data" .. "/lazy/lazy.nvim/lua/lazy",
          },
          maxPreload = 100000,
          preloadFileSize = 10000,
        },
      },
    },
  }
end

return M
