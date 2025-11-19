-- Completion configuration with Copilot and cmp properly integrated
-- Tab = Copilot, Enter = LSP, Down/Up = Navigate

require "custom.snippets"

local lspkind = require "lspkind"
local cmp = require "cmp"
local luasnip = require "luasnip"

-- Initialize lspkind
lspkind.init {
  symbol_map = {
    Copilot = "",
  },
}

vim.api.nvim_set_hl(0, "CmpItemKindCopilot", { fg = "#6CC644" })

-- Formatting function
local kind_formatter = lspkind.cmp_format {
  mode = "symbol_text",
  maxwidth = 50,
  ellipsis_char = "...",
  menu = {
    buffer = "[buf]",
    nvim_lsp = "[LSP]",
    path = "[path]",
    luasnip = "[snip]",
  },
}

-- Copilot Tab handler function
local function copilot_tab_handler()
  local copilot_suggestion = vim.fn["copilot#Accept"]("")
  if copilot_suggestion ~= "" then
    return copilot_suggestion
  end
  return "<Tab>"
end

-- Store globally for use in cmp mappings
_G.copilot_tab_handler = copilot_tab_handler

-- Setup cmp
cmp.setup {
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  window = {
    completion = cmp.config.window.bordered(),
    documentation = cmp.config.window.bordered(),
  },
  experimental = {
    ghost_text = true,
  },
  mapping = {
    -- Navigation: Down/Up arrows (NO Tab/Shift-Tab)
    ["<Down>"] = cmp.mapping.select_next_item { behavior = cmp.SelectBehavior.Select },
    ["<Up>"] = cmp.mapping.select_prev_item { behavior = cmp.SelectBehavior.Select },
    
    -- Tab: Check Copilot first, then fallback
    ["<Tab>"] = cmp.mapping(function(fallback)
      -- Check Copilot first
      local copilot_suggestion = vim.fn["copilot#Accept"]("")
      if copilot_suggestion ~= "" then
        -- Close cmp menu and insert Copilot suggestion
        cmp.abort()
        vim.api.nvim_feedkeys(copilot_suggestion, "n", false)
        return
      end
      -- No Copilot suggestion, fallback to normal Tab
      fallback()
    end, { "i", "s" }),
    
    -- Shift-Tab: Do nothing (prevent navigation)
    ["<S-Tab>"] = cmp.mapping(function(fallback)
      fallback()
    end, { "i", "s" }),
    
    -- Enter: Accept LSP/cmp suggestion
    ["<CR>"] = cmp.mapping.confirm { select = true },
    
    -- Other controls
    ["<C-b>"] = cmp.mapping.scroll_docs(-4),
    ["<C-f>"] = cmp.mapping.scroll_docs(4),
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<C-e>"] = cmp.mapping.abort(),
    
    -- Luasnip navigation
    ["<C-]>"] = cmp.mapping(function()
      if luasnip.jumpable(1) then
        luasnip.jump(1)
      end
    end, { "i", "s" }),
    ["<C-[>"] = cmp.mapping(function()
      if luasnip.jumpable(-1) then
        luasnip.jump(-1)
      end
    end, { "i", "s" }),
  },
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
    { name = "luasnip" },
    { name = "buffer" },
    { name = "path" },
  }),
  formatting = {
    format = kind_formatter,
  },
}

-- Global Tab mapping for Copilot (when cmp menu is not visible)
-- This is set up in Copilot's config, but we ensure it works here too
vim.schedule(function()
  -- Set up Tab to check Copilot when cmp menu is not active
  vim.keymap.set("i", "<Tab>", function()
    -- Check Copilot first
    local copilot_suggestion = vim.fn["copilot#Accept"]("")
    if copilot_suggestion ~= "" then
      return copilot_suggestion
    end
    -- Normal Tab for indentation
    return "<Tab>"
  end, { expr = true, replace_keycodes = false, silent = true })
end)

