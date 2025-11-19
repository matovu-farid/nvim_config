local map = vim.keymap.set
local input = vim.ui.input
local wk = require "which-key"

-- Import project telescope
local projectTelescope = require "custom.project-telescope"
local telescopeBuiltins = require "telescope.builtin"

-- ============================================================================
-- UTILITY FUNCTIONS
-- ============================================================================
function Split(s, delimiter)
  local result = {}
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
      local termCommand = '2TermExec cmd="' .. cmd .. '"'
      vim.cmd(termCommand)
    end
  end)
end

local function SaveFile()
  vim.lsp.buf.format({ async = false })
  vim.cmd("wall")
end

-- ============================================================================
-- BASIC MAPPINGS
-- ============================================================================
map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- Global save shortcut (Ctrl+S like Cursor)
map({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr>")

-- Auto-clear search highlight once search is confirmed with Enter
vim.api.nvim_create_autocmd("CmdlineEnter", {
  pattern = { "/", "?" },
  callback = function()
    vim.opt.hlsearch = true
  end,
})

vim.api.nvim_create_autocmd("CmdlineLeave", {
  pattern = { "/", "?" },
  callback = function()
    vim.schedule(function()
      if vim.v.hlsearch == 1 then
        vim.cmd.nohlsearch()
      end
    end)
  end,
})

-- Window navigation
map("n", "<C-j>", "<C-w><C-j>")
map("n", "<C-k>", "<C-w><C-k>")
map("n", "<C-l>", "<C-w><C-l>")
map("n", "<C-h>", "<C-w><C-h>")

-- Window movement shortcuts (Cursor-like)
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
map("n", "<left>", "gT")
map("n", "<right>", "gt")

-- Directory navigation
map("n", "-", "<cmd>Oil<CR>", { desc = "Open parent directory" })

-- File operations
map("n", "<leader>z", ":qa<CR>", { desc = "Quit all" })
map("n", "<leader>q", ":q<CR>", { desc = "Quit Window" })
map("n", "<leader>sa", SaveFile, { desc = "Save all files" })
map("n", "<leader>x", ":source %<CR>", { desc = "Source current file" })

-- Expand 'aa' into 'AvanteAsk' in the command line (optional - uncomment if avante is installed)
-- vim.cmd([[cab aa AvanteAsk]])

-- ============================================================================
-- TELESCOPE MAPPINGS
-- ============================================================================
map("n", "<leader>ff", function() projectTelescope.find_files() end, { desc = "Find files (project-aware)" })
map("n", "<leader>jj", function() projectTelescope.live_grep() end, { desc = "Live grep (project-aware)" })

-- Command to show current project root
vim.api.nvim_create_user_command("ProjectRoot", function()
  projectTelescope.show_project_root()
end, { desc = "Show current project root" })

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

-- Standard LSP keymaps (work on all LSP buffers including Rust)
-- Set up LSP keymaps when LSP attaches to a buffer
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", {}),
  callback = function(ev)
    local bufnr = ev.buf
    local opts = { buffer = bufnr, desc = "" }

    -- Standard LSP keymaps (always available)
    map("n", "gd", vim.lsp.buf.definition, vim.tbl_extend("force", opts, { desc = "Go to definition" }))
    map("n", "gD", vim.lsp.buf.declaration, vim.tbl_extend("force", opts, { desc = "Go to declaration" }))
    map("n", "gi", vim.lsp.buf.implementation, vim.tbl_extend("force", opts, { desc = "Go to implementation" }))
    map("n", "gr", vim.lsp.buf.references, vim.tbl_extend("force", opts, { desc = "References" }))
    map("n", "K", vim.lsp.buf.hover, vim.tbl_extend("force", opts, { desc = "Hover" }))
    map("n", "<C-k>", vim.lsp.buf.signature_help, vim.tbl_extend("force", opts, { desc = "Signature help" }))
    map("n", "<leader>rn", vim.lsp.buf.rename, vim.tbl_extend("force", opts, { desc = "Rename" }))
    map("n", "<leader>ca", vim.lsp.buf.code_action, vim.tbl_extend("force", opts, { desc = "Code action" }))
    map("n", "<leader>f", function()
      vim.lsp.buf.format({ async = true })
    end, vim.tbl_extend("force", opts, { desc = "Format" }))

    -- Try to use LSP Saga enhanced keymaps if available
    vim.defer_fn(function()
      local saga_ok, saga = pcall(require, "lspsaga")
      if saga_ok and saga then
        -- Override with Saga functions if they exist
        if type(saga.lsp_finder) == "function" then
          map("n", "gd", saga.lsp_finder, vim.tbl_extend("force", opts, { desc = "LSP Finder (Saga)" }))
        end
        if type(saga.hover_doc) == "function" then
          map("n", "K", saga.hover_doc, vim.tbl_extend("force", opts, { desc = "Hover (Saga)" }))
        end
        if type(saga.signature_help) == "function" then
          map("n", "<C-k>", saga.signature_help, vim.tbl_extend("force", opts, { desc = "Signature help (Saga)" }))
        end
        if type(saga.rename) == "function" then
          map("n", "<leader>rn", saga.rename, vim.tbl_extend("force", opts, { desc = "Rename (Saga)" }))
        end
        if type(saga.code_action) == "function" then
          map("n", "<leader>ca", saga.code_action, vim.tbl_extend("force", opts, { desc = "Code action (Saga)" }))
        end
        if type(saga.outline) == "function" then
          map("n", "<leader>o", saga.outline, vim.tbl_extend("force", opts, { desc = "Outline (Saga)" }))
        end
        if saga.diagnostic then
          if type(saga.diagnostic.goto_prev) == "function" then
            map("n", "[e", saga.diagnostic.goto_prev,
              vim.tbl_extend("force", opts, { desc = "Previous diagnostic (Saga)" }))
            map("n", "]e", saga.diagnostic.goto_next, vim.tbl_extend("force", opts, { desc = "Next diagnostic (Saga)" }))
          end
          if type(saga.diagnostic.show_line_diagnostics) == "function" then
            map("n", "<leader>cd", saga.diagnostic.show_line_diagnostics,
              vim.tbl_extend("force", opts, { desc = "Line diagnostics (Saga)" }))
          end
        end

        -- Additional LSP Saga commands via keymaps
        map("n", "<leader>lf", "<cmd>Lspsaga finder<cr>", vim.tbl_extend("force", opts, { desc = "LSP Finder" }))
        map("n", "<leader>lo", "<cmd>Lspsaga outline<cr>", vim.tbl_extend("force", opts, { desc = "LSP Outline" }))
        map("n", "<leader>lh", "<cmd>Lspsaga hover_doc<cr>", vim.tbl_extend("force", opts, { desc = "Hover (Saga)" }))
        map("n", "<leader>lr", "<cmd>Lspsaga rename<cr>", vim.tbl_extend("force", opts, { desc = "Rename (Saga)" }))
        map("n", "<leader>la", "<cmd>Lspsaga code_action<cr>",
          vim.tbl_extend("force", opts, { desc = "Code action (Saga)" }))
        map("n", "<leader>ls", "<cmd>Lspsaga signature_help<cr>",
          vim.tbl_extend("force", opts, { desc = "Signature help (Saga)" }))
        map("n", "<leader>lc", "<cmd>Lspsaga incoming_calls<cr>",
          vim.tbl_extend("force", opts, { desc = "Incoming calls" }))
        map("n", "<leader>lC", "<cmd>Lspsaga outgoing_calls<cr>",
          vim.tbl_extend("force", opts, { desc = "Outgoing calls" }))
        map("n", "<leader>ldi", "<cmd>Lspsaga show_line_diagnostics<cr>",
          vim.tbl_extend("force", opts, { desc = "Line diagnostics" }))
        map("n", "<leader>ldc", "<cmd>Lspsaga show_cursor_diagnostics<cr>",
          vim.tbl_extend("force", opts, { desc = "Cursor diagnostics" }))
        map("n", "<leader>ldb", "<cmd>Lspsaga show_buf_diagnostics<cr>",
          vim.tbl_extend("force", opts, { desc = "Buffer diagnostics" }))
      end
    end, 100)
  end,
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
  { "<leader>la",  vim.lsp.buf.code_action,           desc = "Code actions" },
  { "<leader>ln",  vim.diagnostic.goto_next,          desc = "Next diagnostic" },
  { "<leader>lp",  vim.diagnostic.goto_prev,          desc = "Previous diagnostic" },
  { "<leader>lf",  desc = "LSP Finder (Saga)" },
  { "<leader>lo",  desc = "LSP Outline (Saga)" },
  { "<leader>lh",  desc = "Hover (Saga)" },
  { "<leader>ls",  desc = "Signature help (Saga)" },
  { "<leader>lc",  desc = "Incoming calls (Saga)" },
  { "<leader>lC",  desc = "Outgoing calls (Saga)" },
  { "<leader>ldi", desc = "Line diagnostics (Saga)" },
  { "<leader>ldc", desc = "Cursor diagnostics (Saga)" },
  { "<leader>ldb", desc = "Buffer diagnostics (Saga)" },
})

-- Quick access to common LSP actions (Cursor-like) - global fallbacks
-- Note: These are also set buffer-locally in LspAttach autocmd above
map("n", "<leader>cr", "<cmd>lua vim.lsp.buf.rename()<cr>", { desc = "Rename symbol" })
map("n", "<leader>cd", "<cmd>lua vim.lsp.buf.definition()<cr>", { desc = "Go to definition" })
map("n", "<leader>ct", "<cmd>lua vim.lsp.buf.type_definition()<cr>", { desc = "Go to type definition" })
map("n", "<leader>ci", "<cmd>lua vim.lsp.buf.implementation()<cr>", { desc = "Go to implementation" })

-- Diagnostics
map("n", "<leader>d", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Toggle diagnostics" })
map("n", "]d", function() vim.diagnostic.goto_next({ count = 1, float = true }) end, { desc = "Next diagnostic" })
map("n", "[d", function() vim.diagnostic.goto_prev({ count = -1, float = true }) end, { desc = "Previous diagnostic" })

-- Quickfix
map("n", "]]", "<cmd>cnext<CR>", { silent = true })
map("n", "[[", "<cmd>cprev<CR>", { silent = true })

-- Quickfix and Location List Group
wk.add({
  { "<leader>Q",  group = "Quickfix" },
  { "<leader>Qn", "<cmd>cnext<CR>",  desc = "Next quickfix" },
  { "<leader>Qp", "<cmd>cprev<CR>",  desc = "Previous quickfix" },
})

-- Todo Comments Group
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
  { "<leader>ap", "<cmd>Copilot panel<CR>",      desc = "Open Copilot panel" },
  { "<leader>as", "<cmd>Copilot status<CR>",     desc = "Check Copilot status" },
})

-- Avante shortcuts (optional - uncomment if avante plugin is installed)
-- wk.add({
--   { "<leader>aa", function() require("avante.api").ask() end, desc = "Avante ask" },
--   { "<leader>ar", function() require("avante.api").refresh() end, desc = "Avante refresh" },
--   { "<leader>ae", function() require("avante.api").edit() end, desc = "Avante edit", mode = "v" },
--   { "<leader>at", "<cmd>AvanteToggle<cr>", desc = "Avante toggle" },
-- })
--
-- map({ "n", "v" }, "<C-a>", function() require("avante.api").ask() end, { noremap = true, silent = true })
-- map("v", "ga", function() require("avante.api").edit() end, { noremap = true, silent = true })
--
-- map("n", "<C-k>", function() require("avante.api").ask() end, { desc = "Open AI chat" })
-- map("v", "<C-k>", function() require("avante.api").edit() end, { desc = "AI edit selection" })

-- ChatGPT Group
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

-- Terminal Group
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

-- Multi-cursor support (like Cursor)
map("n", "<M-d>", "<Plug>(VM-Add-Cursor-Down)", { desc = "Add cursor below" })
map("n", "<M-u>", "<Plug>(VM-Add-Cursor-Up)", { desc = "Add cursor above" })
map("n", "<M-n>", "<Plug>(VM-Find-Under)", { desc = "Find and select next occurrence" })

-- ============================================================================
-- GIT MAPPINGS
-- ============================================================================
local function stageAll()
  vim.cmd "Git add ."
end

local function stageCurrent()
  vim.cmd "Git add %"
end

local function commit(stager)
  stager()
  input({ prompt = "Commit message: " }, function(message)
    if message ~= "" then
      vim.cmd('Git commit -m "' .. message .. '"')
    end
    return message
  end)
end

local function commitAll()
  commit(stageAll)
end

local function commitCurrent()
  commit(stageCurrent)
end

local function push()
  vim.cmd "Git push"
end

local function status()
  vim.cmd "Git status"
end

local function diff()
  vim.cmd "Git diff ."
end

local function create_repo()
  input({ prompt = "Repo name: " }, function(name)
    if name ~= "" then
      vim.cmd("!gh repo create " .. name .. " --public --push --source .")
    end
  end)
end

wk.add({
  { "<leader>g",   group = "Git" },
  { "<leader>gs",  status,             desc = "Git status" },
  { "<leader>gd",  diff,               desc = "Git diff" },
  { "<leader>lg",  "<cmd>LazyGit<cr>", desc = "LazyGit" },
  { "<leader>gc",  group = "Commit" },
  { "<leader>gca", commitAll,          desc = "Git commit all" },
  { "<leader>gcc", commitCurrent,      desc = "Git commit current file" },
  { "<leader>gp",  push,               desc = "Git push" },
  { "<leader>gr",  create_repo,        desc = "Create a new github repo" },
})

-- ============================================================================
-- TROUBLE MAPPINGS
-- ============================================================================
wk.add({
  { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>",                        desc = "Diagnostics (Trouble)" },
  { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",           desc = "Buffer Diagnostics (Trouble)" },
  { "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>",                desc = "Symbols (Trouble)" },
  { "<leader>cl", "<cmd>Trouble lsp toggle focus=false win.position=right<cr>", desc = "LSP Definitions / references / ... (Trouble)" },
  { "<leader>xL", "<cmd>Trouble loclist toggle<cr>",                            desc = "Location List (Trouble)" },
  { "<leader>xQ", "<cmd>Trouble qflist toggle<cr>",                             desc = "Quickfix List (Trouble)" },
})

-- ============================================================================
-- SCRATCH BUFFER
-- ============================================================================
local scratch = require "scratch"
wk.add({
  { "<leader>bs", "<cmd>Scratch<cr>",      desc = "Scratch Buffer",         mode = "n" },
  { "<leader>bS", "<cmd>ScratchSplit<cr>", desc = "Scratch Buffer (split)", mode = "n" },
})

-- ============================================================================
-- QUICKFIX HELPER
-- ============================================================================
wk.add({
  { "<leader>co", "<cmd>QFToggle!<cr>", desc = "Toggle quickfix" },
  { "<leader>cn", "<cmd>cnext<cr>",     desc = "Next quickfix" },
  { "<leader>cp", "<cmd>cprev<cr>",     desc = "Previous quickfix" },
})
