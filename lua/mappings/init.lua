require "nvchad.mappings"
require "mappings.git"
require "mappings.treesitter"
require "mappings.terminal"

local scratch = require "scratch"
local telescopeBuiltins = require "telescope.builtin"
local projectTelescope = require "configs.project-telescope"
local wk = require "which-key"

local map = vim.keymap.set
local input = vim.ui.input

-- ============================================================================
-- UTILITY FUNCTIONS
-- ============================================================================
function Split(s, delimiter)
  result = {}
  for match in (s .. delimiter):gmatch("(.-)" .. delimiter) do
    table.insert(result, match)
  end
  return result
end

function PrintTable(table)
  for k, v in pairs(table) do
    print(k, v)
  end
end

local function syscall()
  input({ prompt = "Enter command: " }, function(cmd)
    if cmd ~= "" then
      local termComand = '2TermExec cmd="' .. cmd .. '"'
      vim.cmd(termComand)
    end
  end)
end

-- ============================================================================
-- BASIC MAPPINGS
-- ============================================================================
-- Command mode shortcuts
map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- -- Override NvChad telescope mappings to use project-aware versions
-- map("n", "<leader>fg", function() projectTelescope.find_files() end, { desc = "Find files (project-aware)" })
-- map("n", "<leader>fw", function() projectTelescope.live_grep() end, { desc = "Live grep (project-aware)" })
-- map("n", "<leader>ff", function() projectTelescope.live_grep() end, { desc = "Live grep (project-aware)" })

-- Command to show current project root
vim.api.nvim_create_user_command("ProjectRoot", function()
  projectTelescope.show_project_root()
end, { desc = "Show current project root" })

-- ============================================================================
-- FILE OPERATIONS
-- ============================================================================
function SaveFile()
  vim.lsp.buf.format({ async = false })
  vim.cmd("wall")
end

function CloseOtherBuffers()
  local current_buf = vim.api.nvim_get_current_buf()
  local buffers = vim.api.nvim_list_bufs()

  for _, buf in ipairs(buffers) do
    if buf ~= current_buf and vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_buf_get_option(buf, 'buflisted') then
      vim.api.nvim_buf_delete(buf, { force = false })
    end
  end
end

map("n", "<leader>z", ":qa<CR>", { desc = "Quit all" })
map("n", "<leader>q", ":q<CR>", { desc = "Quit Window" })
map("n", "<leader>sa", SaveFile, { desc = "Save all files" })
map("n", "<leader>x", ":source %<CR>", { desc = "Source current file" })
map("n", "<leader>on", CloseOtherBuffers, { desc = "Close all other buffers" })



-- Expand 'aa' into 'AvanteAsk' in the command line
vim.cmd([[cab aa AvanteAsk]])

-- ============================================================================
-- WHICH-KEY GROUPS
-- ============================================================================



-- Navigation Group
wk.add({
  { "<leader>n",  group = "Navigation" },
  { "<leader>nh", telescopeBuiltins.help_tags,                  desc = "Search help tags" },
  { "<leader>nr", telescopeBuiltins.resume,                     desc = "Resume last telescope" },
  { "<leader>np", "<cmd>Telescope neovim-project discover<CR>", desc = "Find project" },
  { "<leader>ny", "<cmd>Telescope neovim-project history<CR>",  desc = "Project history" },
  { "<leader>nl", "<cmd>NeovimProjectLoadRecent<CR>",           desc = "Load recent project" },
})

-- Window Management Group
wk.add({
  { "<leader>w",  group = "Window Management" },
  { "<leader>wh", "<cmd>vertical wincmd H<CR>", desc = "Move buffer left" },
  { "<leader>wj", "<cmd>wincmd J<CR>",          desc = "Move buffer down" },
  { "<leader>wk", "<cmd>wincmd K<CR>",          desc = "Move buffer up" },
  { "<leader>wl", "<cmd>vertical wincmd L<CR>", desc = "Move buffer right" },
  { "<leader>ws", "<cmd>split<CR>",             desc = "Horizontal split" },
  { "<leader>wv", "<cmd>vertical split<CR>",    desc = "Vertical split" },
  { "<leader>wt", "<cmd>tab split<CR>",         desc = "New tab" },
  { "<leader>wo", "<cmd>only<CR>",              desc = "Close other windows" },
})

-- LSP and Code Actions Group
wk.add({
  { "<leader>l",  group = "LSP & Code" },
  { "<leader>ld", vim.lsp.buf.definition,      desc = "Go to definition" },
  { "<leader>lt", vim.lsp.buf.type_definition, desc = "Go to type definition" },
  {
    "<leader>lr",
    function()
      input({ prompt = "New name: " }, vim.lsp.buf.rename)
    end,
    desc = "Rename symbol"
  },
  { "<leader>la", vim.lsp.buf.code_action,  desc = "Code actions" },
  { "<leader>ln", vim.diagnostic.goto_next, desc = "Next diagnostic" },
  { "<leader>lp", vim.diagnostic.goto_prev, desc = "Previous diagnostic" },
})

-- Quickfix and Location List Group (moved to <leader>Q to avoid conflict)
wk.add({
  { "<leader>Q",  group = "Quickfix" },
  { "<leader>Qn", "<cmd>cnext<CR>",  desc = "Next quickfix" },
  { "<leader>Qp", "<cmd>cprev<CR>",  desc = "Previous quickfix" },
})

-- Todo Comments Group (moved to <leader>T to avoid conflict with Terminal)
wk.add({
  { "<leader>T", group = "Todo Comments" },
  {
    "<leader>Tn",
    function()
      require("todo-comments").jump_next()
    end,
    desc = "Next todo comment"
  },
  {
    "<leader>Tp",
    function()
      require("todo-comments").jump_prev()
    end,
    desc = "Previous todo comment"
  },
})

-- Snippets Group
wk.add({
  { "<leader>S", group = "Snippets" },
  {
    "<leader>Sa",
    function()
      require("scissors").addNewSnippet()
    end,
    desc = "Add new snippet"
  },
  {
    "<leader>Se",
    function()
      require("scissors").editSnippet()
    end,
    desc = "Edit snippet"
  },
})

-- AI and Code Completion Group (Cursor-like)
wk.add({
  { "<leader>a",  group = "AI & Code Completion" },
  { "<leader>aa", function() require("avante.api").ask() end,     desc = "Avante ask" },
  { "<leader>ar", function() require("avante.api").refresh() end, desc = "Avante refresh" },
  { "<leader>ae", function() require("avante.api").edit() end,    desc = "Avante edit",         mode = "v" },
  { "<leader>at", "<cmd>AvanteToggle<cr>",                        desc = "Avante toggle" },
  { "<leader>ap", "<cmd>Copilot panel<CR>",                       desc = "Open Copilot panel" },
  { "<leader>as", "<cmd>Copilot status<CR>",                      desc = "Check Copilot status" },
  {
    "<leader>ad",
    function()
      print("Copilot settings:")
      print("  copilot_no_tab_map = " .. tostring(vim.g.copilot_no_tab_map))
      print("  copilot_assume_mapped = " .. tostring(vim.g.copilot_assume_mapped))
      vim.cmd("Copilot status")
    end,
    desc = "Debug Copilot configuration"
  },
})

-- ChatGPT Group (existing)
wk.add({
  { "<leader>c",  group = "ChatGPT" },
  { "<leader>ch", "<cmd>ChatGPT<CR>",                              desc = "ChatGPT" },
  { "<leader>ce", "<cmd>ChatGPTEditWithInstruction<CR>",           desc = "Edit with instruction",     mode = { "n", "v" } },
  { "<leader>cg", "<cmd>ChatGPTRun grammar_correction<CR>",        desc = "Grammar Correction",        mode = { "n", "v" } },
  { "<leader>ct", "<cmd>ChatGPTRun translate<CR>",                 desc = "Translate",                 mode = { "n", "v" } },
  { "<leader>ck", "<cmd>ChatGPTRun keywords<CR>",                  desc = "Keywords",                  mode = { "n", "v" } },
  { "<leader>cd", "<cmd>ChatGPTRun docstring<CR>",                 desc = "Docstring",                 mode = { "n", "v" } },
  { "<leader>cu", "<cmd>ChatGPTRun add_tests<CR>",                 desc = "Add Tests",                 mode = { "n", "v" } },
  { "<leader>co", "<cmd>ChatGPTRun optimize_code<CR>",             desc = "Optimize Code",             mode = { "n", "v" } },
  { "<leader>cs", "<cmd>ChatGPTRun summarize<CR>",                 desc = "Summarize",                 mode = { "n", "v" } },
  { "<leader>cf", "<cmd>ChatGPTRun fix_bugs<CR>",                  desc = "Fix Bugs",                  mode = { "n", "v" } },
  { "<leader>cx", "<cmd>ChatGPTRun explain_code<CR>",              desc = "Explain Code",              mode = { "n", "v" } },
  { "<leader>cr", "<cmd>ChatGPTRun roxygen_edit<CR>",              desc = "Roxygen Edit",              mode = { "n", "v" } },
  { "<leader>cl", "<cmd>ChatGPTRun code_readability_analysis<CR>", desc = "Code Readability Analysis", mode = { "n", "v" } },
})

-- Terminal Group (moved to <leader>tr as direct mapping to avoid conflict)
wk.add({
  { "<leader>tr", syscall, desc = "Run terminal command" },
})

-- Package Info Group
wk.add({
  { "<leader>p",  group = "Package Info" },
  { "<leader>ps", "<cmd>lua require('package-info').show()<cr>", desc = "Show package info" },
})

-- Modern Editor Features Group (Cursor-like)
wk.add({
  { "<leader>m",  group = "Modern Editor Features" },
  { "<leader>mc", "<cmd>lua require('spectre').open()<cr>",                               desc = "Multi-file search & replace" },
  { "<leader>ms", "<cmd>lua require('spectre').open_visual({select_word=true})<cr>",      desc = "Search current word" },
  { "<leader>mf", "<cmd>lua require('spectre').open_file_search({select_word=true})<cr>", desc = "Search in current file" },
  { "<leader>mo", "<cmd>AerialToggle!<cr>",                                               desc = "Toggle code outline" },
  { "<leader>mg", "<cmd>AerialGo<cr>",                                                    desc = "Go to symbol in outline" },
  { "<leader>mn", "<cmd>AerialNav<cr>",                                                   desc = "Navigate outline" },
  { "<leader>me", "<cmd>Neotree toggle<cr>",                                              desc = "Toggle file explorer" },
  { "<leader>mt", "<cmd>ToggleTerm<cr>",                                                  desc = "Toggle terminal" },
})

-- Quick Actions Group (Cursor-like)
wk.add({
  { "<leader>q",  group = "Quick Actions" },
  { "<leader>qs", "<cmd>w<cr>",                                 desc = "Save file" },
  { "<leader>qa", "<cmd>wa<cr>",                                desc = "Save all files" },
  { "<leader>qq", "<cmd>qa<cr>",                                desc = "Quit all" },
  { "<leader>qf", function() projectTelescope.find_files() end, desc = "Find files" },
  { "<leader>qg", function() projectTelescope.live_grep() end,  desc = "Search in files" },
  { "<leader>qb", "<cmd>Telescope buffers<cr>",                 desc = "Switch buffer" },
  { "<leader>qh", "<cmd>Telescope help_tags<cr>",               desc = "Help" },
  { "<leader>qr", "<cmd>Telescope resume<cr>",                  desc = "Resume last search" },
})

-- ============================================================================
-- CURSOR-LIKE KEYBINDINGS
-- ============================================================================

-- Global save shortcut (Ctrl+S like Cursor)
map({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr>")

-- Multi-cursor support (like Cursor)
map("n", "<M-d>", "<Plug>(VM-Add-Cursor-Down)", { desc = "Add cursor below" })
map("n", "<M-u>", "<Plug>(VM-Add-Cursor-Up)", { desc = "Add cursor above" })
map("n", "<M-n>", "<Plug>(VM-Find-Under)", { desc = "Find and select next occurrence" })

-- Window movement shortcuts
map("n", "gl", "<cmd>vertical wincmd L<CR>", { silent = true, noremap = true, desc = "Move buffer right" })
map("n", "gh", "<cmd>vertical wincmd H<CR>", { silent = true, noremap = true, desc = "Move buffer left" })
map("n", "gj", "<cmd>wincmd J<CR>", { silent = true, noremap = true, desc = "Move buffer down" })
map("n", "gk", "<cmd>wincmd K<CR>", { silent = true, noremap = true, desc = "Move buffer up" })

-- Split shortcuts (like Cursor)
map("n", "<C-w>|", "<cmd>vertical split<CR>", { silent = true, noremap = true, desc = "Vertical split" })
map("n", "<C-w>_", "<cmd>split<CR>", { silent = true, noremap = true, desc = "Horizontal split" })
map("n", "<C-w>v", "<cmd>vertical split<CR>", { silent = true, noremap = true, desc = "Vertical split" })
map("n", "<C-w>s", "<cmd>split<CR>", { silent = true, noremap = true, desc = "Horizontal split" })

-- Tab shortcuts (like Cursor)
map("n", "gt", "<cmd>tab split<CR>", { silent = true, noremap = true, desc = "New tab" })
map("n", "<C-t>", "<cmd>tab split<CR>", { silent = true, noremap = true, desc = "New tab" })

-- Directory navigation
map("n", "-", "<cmd>Oil<CR>", { desc = "Open parent directory" })



-- Avante shortcuts (Cursor-like)
vim.keymap.set({ "n", "v" }, "<C-a>", function() require("avante.api").ask() end, { noremap = true, silent = true })
vim.keymap.set("v", "ga", function() require("avante.api").edit() end, { noremap = true, silent = true })

-- AI Chat shortcuts (like Cursor's Cmd+K)
map("n", "<C-k>", function() require("avante.api").ask() end, { desc = "Open AI chat" })
map("v", "<C-k>", function() require("avante.api").edit() end, { desc = "AI edit selection" })

-- Copilot (enhanced for Cursor-like experience)
-- Tab is configured in lua/plugins/init.lua to accept suggestions
-- Additional mappings are defined there as well

-- Quick access to common actions (Cursor-like)
map("n", "<leader>ca", "<cmd>lua vim.lsp.buf.code_action()<cr>", { desc = "Code actions" })
map("n", "<leader>cr", "<cmd>lua vim.lsp.buf.rename()<cr>", { desc = "Rename symbol" })
map("n", "<leader>cd", "<cmd>lua vim.lsp.buf.definition()<cr>", { desc = "Go to definition" })
map("n", "<leader>ct", "<cmd>lua vim.lsp.buf.type_definition()<cr>", { desc = "Go to type definition" })
map("n", "<leader>ci", "<cmd>lua vim.lsp.buf.implementation()<cr>", { desc = "Go to implementation" })
map("n", "<leader>cr", "<cmd>lua vim.lsp.buf.references()<cr>", { desc = "Show references" })

-- Luasnip
local ls = require "luasnip"
map({ "i", "s" }, "<C-]>", function()
  ls.jump(1)
end, { silent = true })
map({ "i", "s" }, "<C-[>", function()
  ls.jump(-1)
end, { silent = true })

-- Quick access to diagnostics (Cursor-like)
map("n", "<leader>d", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Toggle diagnostics" })
map("n", "]d", "<cmd>lua vim.diagnostic.goto_next()<cr>", { desc = "Next diagnostic" })
map("n", "[d", "<cmd>lua vim.diagnostic.goto_prev()<cr>", { desc = "Previous diagnostic" })
-- map('n', '<leader>h', ':noh<CR>', { desc = 'Clear search highlight', silent = true })
