return {
  {
    "ThePrimeagen/harpoon",
    config = function()
      require("harpoon").setup({})
    end,
  },
  {
    "stevearc/conform.nvim",
    -- event = 'BufWritePre', -- uncomment for format on save
    opts = require "configs.conform",
  },
  {
    "luckasRanarison/tailwind-tools.nvim",
    name = "tailwind-tools",
    build = ":UpdateRemotePlugins",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-telescope/telescope.nvim", -- optional
      "neovim/nvim-lspconfig",         -- optional
    },
    config = function()
      require("tailwind-tools").setup()
    end,
    opts = {} -- your configuration
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require("nvchad.configs.lspconfig").defaults()
      local lsp_config = require "configs.lspconfig"
      -- Apply any additional LSP configurations
      if lsp_config and lsp_config.lua_ls then
        -- This will be handled by NvChad's LSP system
      end
    end,
  },

  -- test new blink - disabled Tab mappings to allow Copilot to handle Tab
  {
    import = "nvchad.blink.lazyspec",
    opts = {
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
      mapping = {
        ["<Tab>"] = nil,   -- Disable Tab in blink to allow Copilot
        ["<S-Tab>"] = nil, -- Disable Shift-Tab in blink
      },
    },
  },

  -- {
  -- 	"nvim-treesitter/nvim-treesitter",
  -- 	opts = {
  -- 		ensure_installed = {
  -- 			"vim", "lua", "vimdoc",
  --      "html", "css"
  -- 		},
  -- 	},
  -- },

  -- These are some examples, uncomment them if you want to see them work!


  -- {
  --   "williamboman/mason.nvim",
  --   opts = {
  --     ensure_installed = {
  --       "lua-language-server",
  --       "stylua",
  --       "html-lsp",
  --       "css-lsp",
  --       "prettier",
  --       "rust-analyzer",
  --     },
  --   },
  -- },
  --
  -- Explicitly declare telescope.nvim to ensure it's at the latest version
  {
    "nvim-telescope/telescope.nvim",
    tag = "0.1.8", -- Latest stable version
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require "configs.telescope"
    end,
    lazy = false,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "vim",
        "lua",
        "vimdoc",
        "python",
        -- web dev
        "html",
        "css",
        "javascript",
        "typescript",
        "tsx",
        "json",
        "yaml",
        "jsdoc",
        "json5",

        "c",
        "cpp",
        "rust",
      },
    },
  },
  {
    "stevearc/oil.nvim",
    opts = {},
    -- Optional dependencies
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("oil").setup {
        view_options = {
          show_hidden = true
        },
      }
    end,
    lazy = false,
  },
  -- { 'echasnovski/mini.icons', version = false },

  {
    "kevinhwang91/nvim-ufo",
    dependencies = { "kevinhwang91/promise-async" },
    lazy = false,
    config = function()
      require("ufo").setup {
        provider_selector = function()
          return { "treesitter", "indent" }
        end,
      }
    end,
  },
  {
    "RRethy/nvim-treesitter-textsubjects",
    config = function()
      require "configs.treesitter"
    end,
    lazy = false,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    config = function()
      require "configs.treesitter"
    end,
    lazy = false,
  },

  { "tpope/vim-fugitive", lazy = false },
  {
    "stevearc/dressing.nvim",
    opts = {},
    lazy = false,
  },
  {
    "rcarriga/nvim-notify",
    dependencies = {
      "nvim-telescope/telescope.nvim",
    },
    event = "VeryLazy",
    opts = {
      stages = "fade_in_slide_out",
      timeout = 4000,
      top_down = false,
    },
    config = function(_, opts)
      require("configs.notify").setup(opts)
    end,
  },
  {
    "chrisgrieser/nvim-scissors",
    dependencies = { "nvim-telescope/telescope.nvim", "L3MON4D3/LuaSnip" },
    opts = {
      snippetDir = "~/.config/nvim/lua/snippets",
    },
    config = function() end,
  }
  ,
  { "tpope/vim-abolish",  lazy = false },
  {
    'nvimdev/lspsaga.nvim',
    config = function()
      require('lspsaga').setup({})
    end,
    dependencies = {
      'nvim-treesitter/nvim-treesitter', -- optional
      'nvim-tree/nvim-web-devicons',     -- optional
    },
    lazy = false,
  },
  { "tpope/vim-surround", lazy = false },
  --   {
  --   'mrcjkb/rustaceanvim',
  --   -- version = '^5', -- Recommended
  --   lazy = false, -- This plugin is already lazy
  -- },
  {
    "coffebar/neovim-project",
    opts = {
      projects = { -- define project roots
        "~/projects/*",
        "~/.config/*",
      },
    },
    init = function()
      -- enable saving the state of plugins in the session
      vim.opt.sessionoptions:append "globals" -- save global variables that start with an uppercase letter and contain at least one lowercase letter.
    end,
    dependencies = {
      { "nvim-lua/plenary.nvim" },
      { "nvim-telescope/telescope.nvim" },
      { "Shatur/neovim-session-manager" },
    },
    lazy = false,
    priority = 100,
    config = function()
      require("neovim-project").setup {
        dashboard_mode = true,
      }
    end,
  },
  {
    "vuki656/package-info.nvim",
    requires = "MunifTanjim/nui.nvim",
    -- event= "BufEnter */**/package.json"
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" }
  },
  {
    "echasnovski/mini.diff",
    config = function()
      require("mini.diff").setup()
    end,
  },
  {
    "HakonHarnes/img-clip.nvim",
  },

  -- {
  --   "folke/flash.nvim",
  --   event = "VeryLazy",
  --   ---@type Flash.Config
  --   opts = {},
  -- -- stylua: ignore
  -- keys = {
  --   { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
  --   { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
  --   { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
  --   { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
  --   { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
  -- },
  -- },
  {
    "xeluxee/competitest.nvim",
    dependencies = "MunifTanjim/nui.nvim",
    config = function()
      require("competitest").setup()
    end,
  },
  {
    "folke/todo-comments.nvim",
    lazy = false,
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      -- your configuration comes here
      -- or leave it empty to use the default settings
      -- refer to the configuration section below
    },
  },
  {
    "https://git.sr.ht/~swaits/scratch.nvim",
    lazy = true,
    keys = {
      { "<leader>bs", "<cmd>Scratch<cr>",      desc = "Scratch Buffer",         mode = "n" },
      { "<leader>bS", "<cmd>ScratchSplit<cr>", desc = "Scratch Buffer (split)", mode = "n" },
    },
    cmd = {
      "Scratch",
      "ScratchSplit",
    },
    opts = {},
  },
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    lazy = false,
    config = function()
      require "configs.terminal"
    end,
  },
  { "tpope/vim-rails",    lazy = false },
  {
    "windwp/nvim-ts-autotag",
    lazy = false,
    config = function()
      require "configs.autotag"
    end,
  },
  -- {
  --   "luckasRanarison/tailwind-tools.nvim",
  --   enabled = false, -- Disabled to avoid deprecation warnings
  --   lazy = false,
  --   dependencies = { "nvim-treesitter/nvim-treesitter" },
  --   opts = {}, -- your configuration
  --   config = function()
  --     local tailwind_tools = require("tailwind-tools")
  --     if tailwind_tools then
  --       tailwind_tools.setup {
  --         -- your configuration
  --       }
  --     end
  --   end,
  -- },
  {
    "nvim-tree/nvim-tree/nvim-tree.lua",
    enabled = false,
  },
  --
  --   {
  --     "tpope/vim-dispatch",
  --     lazy = false,
  --   },
  --   {
  --     "tpope/vim-dadbod",
  --     lazy = false,
  --   },
  --   {
  --     "tpope/vim-unimpaired",
  --     lazy = false,
  --   },
  --   {
  --     "kdheepak/lazygit.nvim",
  --     cmd = {
  --       "LazyGit",
  --       "LazyGitConfig",
  --       "LazyGitCurrentFile",
  --       "LazyGitFilter",
  --       "LazyGitFilterCurrentFile",
  --     },
  --     -- optional for floating window border decoration
  --     dependencies = {
  --       "nvim-lua/plenary.nvim",
  --     },
  --     -- setting the keybinding for LazyGit with 'keys' is recommended in
  --     -- order to load the plugin when the command is run for the first time
  --     keys = {
  --       { "<leader>lg", "<cmd>LazyGit<cr>", desc = "LazyGit" },
  --     },
  --   },
  --   {
  --     "arminveres/md-pdf.nvim",
  --     branch = "main", -- you can assume that main is somewhat stable until releases will be made
  --     lazy = true,
  --     keys = {
  --       {
  --         "<leader>,",
  --         function()
  --           require("md-pdf").convert_md_to_pdf()
  --         end,
  --         desc = "Markdown preview",
  --       },
  --     },
  --     opts = {},
  --   },
  {
    "folke/trouble.nvim",
    opts = {}, -- for default options, refer to the configuration section for custom setup.
    cmd = "Trouble",
    keys = {
      {
        "<leader>xx",
        "<cmd>Trouble diagnostics toggle<cr>",
        desc = "Diagnostics (Trouble)",
      },
      {
        "<leader>xX",
        "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
        desc = "Buffer Diagnostics (Trouble)",
      },
      {
        "<leader>cs",
        "<cmd>Trouble symbols toggle focus=false<cr>",
        desc = "Symbols (Trouble)",
      },
      {
        "<leader>cl",
        "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
        desc = "LSP Definitions / references / ... (Trouble)",
      },
      {
        "<leader>xL",
        "<cmd>Trouble loclist toggle<cr>",
        desc = "Location List (Trouble)",
      },
      {
        "<leader>xQ",
        "<cmd>Trouble qflist toggle<cr>",
        desc = "Quickfix List (Trouble)",
      },
    },
  },

  -- ============================================================================
  -- CURSOR-LIKE AI FEATURES
  -- ============================================================================
  --
  -- {
  --   "github/copilot.vim",
  --   lazy = false,
  --   -- Load after cmp so Tab mapping can override cmp's Tab mapping
  --   priority = 100,
  --   init = function()
  --     -- Disable Copilot's default <Tab> mapping to avoid conflicts
  --     vim.g.copilot_assume_mapped = false
  --     -- vim.g.copilot_no_tab_map = true
  --     vim.g.copilot_filetypes = {
  --       ["*"] = true,
  --     }
  --   end,
  --   config = function()
  --     -- Copilot Tab handler function
  --     local function copilot_tab_handler()
  --       -- Check if Copilot has a suggestion first
  --       local copilot_suggestion = vim.fn['copilot#Accept']('')
  --       if copilot_suggestion ~= '' then
  --         return copilot_suggestion
  --       end
  --       -- If no Copilot suggestion, allow Tab to work normally (for indentation)
  --       return '<Tab>'
  --     end
  --
  --     -- Function to set up Copilot Tab mapping
  --     local function setup_copilot_tab()
  --       -- Remove any existing Tab mapping first
  --       pcall(vim.keymap.del, 'i', '<Tab>')
  --
  --       -- Set up Copilot Tab mapping - this will override everything
  --       vim.keymap.set('i', '<Tab>', copilot_tab_handler, { expr = true, replace_keycodes = false, silent = true })
  --     end
  --
  --     -- Store the handler globally so cmp can use it
  --     _G.copilot_tab_handler = copilot_tab_handler
  --
  --     -- Set up immediately
  --     vim.schedule(setup_copilot_tab)
  --
  --     -- Also set up after a delay to override any mappings that load later
  --     vim.defer_fn(setup_copilot_tab, 300)
  --
  --     -- Set up on every buffer to ensure it persists
  --     vim.api.nvim_create_autocmd("BufEnter", {
  --       pattern = "*",
  --       callback = function()
  --         vim.schedule(setup_copilot_tab)
  --       end,
  --     })
  --
  --     -- Aggressively override Tab when cmp menu is visible
  --     vim.api.nvim_create_autocmd("User", {
  --       pattern = "CmpMenuOpen",
  --       callback = function()
  --         -- Remove Tab from cmp when menu opens
  --         local cmp = require("cmp")
  --         if cmp then
  --           pcall(function()
  --             -- Force override Tab mapping in cmp
  --             local config = cmp.get_config()
  --             if config and config.mapping then
  --               config.mapping["<Tab>"] = nil
  --               config.mapping["<S-Tab>"] = nil
  --             end
  --           end)
  --         end
  --         -- Ensure our Copilot Tab mapping is active
  --         setup_copilot_tab()
  --       end,
  --     })
  --
  --     -- Additional key mappings for better control
  --     vim.keymap.set('i', '<C-J>', '<Plug>(copilot-next)', { silent = true, noremap = false })
  --     vim.keymap.set('i', '<C-K>', '<Plug>(copilot-previous)', { silent = true, noremap = false })
  --     vim.keymap.set('i', '<C-\\>', '<Plug>(copilot-dismiss)', { silent = true, noremap = false })
  --
  --     -- Enable ghost text
  --     vim.cmd([[
  --     highlight CopilotSuggestion guifg=#555555 ctermfg=8
  --   ]])
  --   end,
  -- },


  -- Multi-cursor support (like Cursor's multi-cursor)
  {
    "mg979/vim-visual-multi",
    lazy = false,
  },

  -- Better search and replace with preview
  {
    "nvim-pack/nvim-spectre",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require('spectre').setup()
    end,
    keys = {
      { "<leader>sr", function() require('spectre').open() end,                                   desc = "Replace in files (Spectre)" },
      { "<leader>sw", function() require('spectre').open_visual({ select_word = true }) end,      desc = "Search current word" },
      { "<leader>sp", function() require('spectre').open_file_search({ select_word = true }) end, desc = "Search on current file" },
    },
  },

  -- Enhanced code actions and quickfix
  {
    "stevearc/qf_helper.nvim",
    opts = {},
    keys = {
      { "<leader>co", "<cmd>QFToggle!<cr>", desc = "Toggle quickfix" },
      { "<leader>cn", "<cmd>cnext<cr>",     desc = "Next quickfix" },
      { "<leader>cp", "<cmd>cprev<cr>",     desc = "Previous quickfix" },
    },
  },

  -- Better code outline and symbols
  {
    "stevearc/aerial.nvim",
    opts = {},
    keys = {
      { "<leader>a",  "<cmd>AerialToggle!<cr>", desc = "Toggle Aerial (outline)" },
      { "<leader>aa", "<cmd>AerialGo<cr>",      desc = "Go to symbol" },
      { "<leader>ar", "<cmd>AerialNav<cr>",     desc = "Aerial navigation" },
    },
  },

  -- Enhanced file explorer with preview
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    cmd = "Neotree",
    keys = {
      { "<C-n>",     "<cmd>Neotree toggle<cr>", desc = "Toggle Neo-tree" },
      { "<leader>e", "<cmd>Neotree focus<cr>",  desc = "Focus Neo-tree" },
    },
    config = function()
      require('neo-tree').setup({
        close_if_last_window = false,
        popup_border_style = "rounded",
        enable_git_status = true,
        enable_diagnostics = true,
        open_files_do_not_replace_types = { "terminal", "Trouble", "trouble", "qf", "Outline" },
        filesystem = {
          bind_to_cwd = false,
          follow_current_file = { enabled = true },
          use_libuv_file_watcher = true,
        },
        window = {
          mappings = {
            ["<space>"] = "none",
          },
        },
        default_component_configs = {
          indent = {
            with_expanders = true,
            expander_collapsed = "",
            expander_expanded = "",
            expander_highlight = "NeoTreeExpander",
          },
        },
      })
    end,
  },

  -- Better terminal integration
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    opts = {
      size = 20,
      open_mapping = [[<c-\>]],
      hide_numbers = true,
      shade_filetypes = {},
      shade_terminals = true,
      shading_factor = 2,
      start_in_insert = true,
      insert_mappings = true,
      persist_size = true,
      direction = "float",
      close_on_exit = true,
      shell = vim.o.shell,
      float_opts = {
        border = "curved",
        winblend = 0,
        highlights = {
          border = "Normal",
          background = "Normal",
        },
      },
    },
  },
  {
    'mrcjkb/rustaceanvim',
    version = '^6', -- Recommended
    lazy = false,   -- This plugin is already lazy
  },
  {
    "rmagatti/auto-session",
    lazy = false,

    ---enables autocomplete for opts
    ---@module "auto-session"
    ---@type AutoSession.Config
    opts = {
      suppressed_dirs = { "~/", "~/Projects", "~/Downloads", "/" },
      -- log_level = 'debug',
    },
  },

  -- Enhanced completion with better UI
  -- Note: This may conflict with nvchad.blink.lazyspec above
  -- If blink is used, we need to override its mappings instead
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "tailwind-tools",
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-cmdline",
      "saadparwaiz1/cmp_luasnip",
      "onsails/lspkind.nvim",
    },
    priority = 1000, -- Load after blink to override mappings
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      -- Aggressively remove Tab mappings from cmp/blink after they load
      vim.schedule(function()
        vim.defer_fn(function()
          -- Method 1: Try to get cmp config and remove Tab mappings
          local ok, config = pcall(cmp.get_config)
          if ok and config and config.mapping then
            config.mapping["<Tab>"] = nil
            config.mapping["<S-Tab>"] = nil
            pcall(cmp.setup, config)
          end

          -- Method 2: Directly unmap Tab from cmp's internal mapping registry
          -- This is a more aggressive approach that should work even if blink overrides
          local cmp_mappings = cmp.mapping
          if cmp_mappings then
            -- Create a dummy mapping that does nothing to override existing ones
            pcall(function()
              cmp.setup.buffer({
                mapping = {
                  ["<Tab>"] = cmp.mapping(function() end, { "i", "s" }),
                  ["<S-Tab>"] = cmp.mapping(function() end, { "i", "s" }),
                },
              })
            end)
          end
        end, 200)
      end)

      -- Global cmp setup
      cmp.setup({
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
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
          -- Enter accepts LSP/cmp suggestions
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          -- Down/Up for navigation (no Tab/Shift-Tab to avoid conflicts with Copilot)
          ["<Down>"] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }),
          ["<Up>"] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }),
          -- Explicitly set Tab to check Copilot first, then fallback
          -- This ensures cmp checks Copilot before navigating the menu
          ["<Tab>"] = cmp.mapping(function(fallback)
            -- Close cmp menu first
            cmp.abort()
            -- Check if Copilot has a suggestion
            local copilot_suggestion = vim.fn['copilot#Accept']('')
            if copilot_suggestion ~= '' then
              -- Insert Copilot suggestion
              vim.api.nvim_feedkeys(copilot_suggestion, 'n', false)
              return
            end
            -- If no Copilot suggestion, insert normal Tab
            vim.api.nvim_feedkeys('<Tab>', 'n', false)
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            -- Do nothing - prevent Tab navigation in cmp menu
            fallback()
          end, { "i", "s" }),
        },
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        }),
        formatting = {
          format = require("lspkind").cmp_format({
            mode = "symbol_text",
            maxwidth = 50,
            ellipsis_char = "...",
            before = function(entry, vim_item)
              return vim_item
            end,
          }),
        },
      })
    end,
  },



}
