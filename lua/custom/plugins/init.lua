return {
  -- ============================================================================
  -- UI & THEMING
  -- ============================================================================

  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    config = function()
      vim.opt.termguicolors = true

      require("catppuccin").setup({
        flavour = "mocha",
        background = {
          light = "latte",
          dark = "mocha",
        },
        integrations = {
          cmp = true,
          gitsigns = true,
          treesitter = true,
          telescope = true,
          neotree = true,
          notify = true,
          which_key = true,
          mini = {
            enabled = true,
            indentscope_color = "lavender",
          },
        },
      })

      vim.cmd.colorscheme "catppuccin-mocha"
    end,
  },
  {
    "rachartier/tiny-inline-diagnostic.nvim",
    event = "VeryLazy",
    -- lazy = false,
    priority = 1000,
    config = function()
      require("tiny-inline-diagnostic").setup({
        options = {
          multilines = {
            enabled = true,
          },
        },
      })
      vim.diagnostic.config({ virtual_text = false }) -- Disable Neovim's default virtual text diagnostics
    end,
  },
  -- ============================================================================
  -- NAVIGATION & MARKS
  -- ============================================================================

  {
    "ThePrimeagen/harpoon",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
    },
    event = "VeryLazy",
    config = function()
      local harpoon = require "harpoon"
      harpoon.setup({
        global_settings = {
          save_on_toggle = true,
          save_on_change = true,
          enter_on_sendcmd = false,
          tmux_autoclose_windows = false,
          excluded_filetypes = { "harpoon" },
          mark_branch = true,
          tabline = false,
          tabline_prefix = "   ",
          tabline_suffix = "   ",
        },
        menu = {
          width = math.max(math.floor(vim.api.nvim_win_get_width(0) * 0.4), 45),
        },
      })

      local mark = require "harpoon.mark"
      local ui = require "harpoon.ui"
      local term = require "harpoon.term"

      local function nav_file(index)
        return function()
          ui.nav_file(index)
        end
      end

      local map = function(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
      end

      -- File mark management
      map("n", "<leader>ha", mark.add_file, "Harpoon add file")
      map("n", "<leader>hm", ui.toggle_quick_menu, "Harpoon quick menu")

      -- Quick navigation between the first four marks
      map("n", "<leader>hh", nav_file(1), "Harpoon go to mark 1")
      map("n", "<leader>hj", nav_file(2), "Harpoon go to mark 2")
      map("n", "<leader>hk", nav_file(3), "Harpoon go to mark 3")
      map("n", "<leader>hl", nav_file(4), "Harpoon go to mark 4")

      -- Telescope integration for Harpoon marks
      local telescope_ok, telescope = pcall(require, "telescope")
      if telescope_ok then
        telescope.load_extension "harpoon"
        map("n", "<leader>hf", "<cmd>Telescope harpoon marks<cr>", "Harpoon marks (Telescope)")
      end

      -- Terminal management (Neovim terminals)
      map("n", "<leader>h1", function()
        term.gotoTerminal(1)
      end, "Harpoon terminal 1")
      map("n", "<leader>h2", function()
        term.gotoTerminal(2)
      end, "Harpoon terminal 2")

      -- tmux integration (if tmux is available)
      local tmux_ok, tmux = pcall(require, "harpoon.tmux")
      if tmux_ok then
        map("n", "<leader>th", function()
          tmux.gotoTerminal(1)
        end, "Harpoon tmux pane 1")
        map("n", "<leader>t2", function()
          tmux.gotoTerminal(2)
        end, "Harpoon tmux pane 2")
      end
    end,
  },

  -- ============================================================================
  -- CORE PLUGINS - COMPLETION (Copilot + cmp)
  -- ============================================================================

  -- Copilot - MUST load first and configure Tab properly
  -- {
  --   "github/copilot.vim",
  --   lazy = false,
  --   priority = 1000, -- Highest priority - load first
  --   init = function()
  --     -- Prefer Claude 4 for Copilot interactions when supported
  --     vim.g.copilot_model = "claude-sonnet-4-20250514"
  --     vim.g.copilot_assume_mapped = false
  --     vim.g.copilot_notification = false
  --
  --     vim.g.copilot_no_tab_map = true
  --     vim.g.copilot_filetypes = {
  --       ["*"] = true,
  --     }
  --   end,
  --   config = function()
  --     -- Additional Copilot key mappings
  --     vim.keymap.set('i', '<C-J>', '<Plug>(copilot-next)', { silent = true, noremap = false })
  --     vim.keymap.set('i', '<C-K>', '<Plug>(copilot-previous)', { silent = true, noremap = false })
  --     vim.keymap.set('i', '<C-\\>', '<Plug>(copilot-dismiss)', { silent = true, noremap = false })
  --
  --     -- Enable ghost text
  --     vim.cmd([[
  --       highlight CopilotSuggestion guifg=#555555 ctermfg=8
  --     ]])
  --   end,
  -- },

  -- nvim-cmp - Load AFTER Copilot, Tab = Copilot, Enter = LSP, Down/Up = Navigate
  {
    "hrsh7th/nvim-cmp",
    lazy = false,
    priority = 900, -- Load after Copilot
    dependencies = {
      "onsails/lspkind.nvim",
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-cmdline",
      { "L3MON4D3/LuaSnip", build = "make install_jsregexp" },
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      require "custom.completion"
    end,
  },

  -- ============================================================================
  -- AI ASSISTANTS
  -- ============================================================================

  {
    "yetone/avante.nvim",
    event = "VeryLazy",
    build = "make",
    opts = {
      instructions_file = "avante.md",
      provider = "claude",
      auto_suggestions_provider = "claude",
      -- Enable diff preview mode
      behaviour = {
        auto_suggestions = false, -- Disable auto-suggestions to prevent direct edits
        auto_set_highlight_group = true,
        auto_set_keymaps = true,
        auto_apply_diff_after_generation = false, -- This is key - prevents auto-applying changes
        support_paste_from_clipboard = false,
      },
      -- Configure diff options
      diff = {
        autojump = true,
        debug = false,
        list_opener = "copen", -- Use quickfix for diff list
      },
      -- Configure hints for better UX
      hints = { enabled = true },
      -- Configure windows for better diff display
      windows = {
        position = "right", -- or "left", "top", "bottom"
        wrap = true,
        width = 30,         -- percentage or absolute value
        sidebar_header = {
          align = "center", -- left, center, right for title
          rounded = true,
        },
      },
      providers = {
        claude = {
          endpoint = "https://api.anthropic.com",
          model = "claude-sonnet-4-20250514",
          timeout = 30000,
          extra_request_body = {
            temperature = 0.6,
            max_tokens = 20480,
          },
        },
      },
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-telescope/telescope.nvim", -- for file_selector provider telescope
      "folke/snacks.nvim",             -- for input provider snacks
      "nvim-tree/nvim-web-devicons",   -- or echasnovski/mini.icons
      "zbirenbaum/copilot.lua",        -- for providers='copilot'

      {
        "MeanderingProgrammer/render-markdown.nvim",
        ft = { "markdown", "Avante" },
        opts = {
          file_types = { "markdown", "Avante" },
        },
      },
      {
        "HakonHarnes/img-clip.nvim",
        event = "VeryLazy",
        opts = {
          default = {
            embed_image_as_base64 = false,
            prompt_for_file_name = false,
            drag_and_drop = { insert_mode = true },
            use_absolute_path = true,
          },
        },
      },
    },
  },

  -- ============================================================================
  -- LSP AND LANGUAGE SUPPORT
  -- ============================================================================

  {
    "williamboman/mason.nvim",
    opts = {
      ensure_installed = {
        "lua-language-server",
        "stylua",
        "html-lsp",
        "css-lsp",
        "prettier",
        "rust-analyzer",
        "rustfmt", -- Rust formatter
        "tailwindcss-language-server",
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      -- Use new vim.lsp.config API (Neovim 0.11+)
      -- Syntax: vim.lsp.config("server_name", { config })
      -- Lua LSP
      vim.lsp.config("lua_ls", {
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
                vim.env.VIMRUNTIME
              },
              maxPreload = 100000,
              preloadFileSize = 10000,
            },
          },
        },
      })
      vim.lsp.enable("lua_ls")

      vim.lsp.config("jsonls", {
        cmd = { "vscode-json-language-server", "--stdio" },
        filetypes = { "json", "jsonc" },
        init_options = {
          provideFormatter = true
        },
        root_markers = { ".git" }

      })
      vim.lsp.enable("jsonls")

      local golsp = require("lsp.gopls")
      local dockerlsp = require("lsp.docker_language_server")
      local gh_actions_ls = require("lsp.gh_actions_ls")
      local html_ls = require("lsp.html")
      local yaml_ls = require("lsp.yaml")
      local svelte = require("lsp.svelte")
      local vue = require("lsp.vue")
      local tailwindcss = require("lsp.tailwindcss")



      vim.lsp.config['gopls'] = golsp
      vim.lsp.enable("gopls")
      vim.lsp.config['dockerlsp'] = dockerlsp
      vim.lsp.enable('dockerlsp')
      vim.lsp.config['gh_actions_ls'] = gh_actions_ls
      vim.lsp.enable('gh_actions_ls')
      vim.lsp.config['htmlls'] = html_ls
      vim.lsp.enable("htmlls")
      vim.lsp.config['yaml_ls'] = yaml_ls
      vim.lsp.enable("yaml_ls")
      vim.lsp.config['svelte_ls'] = svelte
      vim.lsp.enable("svelte_ls")
      vim.lsp.config['vue_ls'] = vue
      vim.lsp.enable("vue_ls")
      vim.lsp.config['tailwindcss_ls'] = tailwindcss
      vim.lsp.enable("tailwindcss_ls")
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities.textDocument.completion.completionItem.snippetSupport = true

      vim.lsp.config('cssls', {
        capabilities = capabilities,
        settings = {
          css = {
            validate = true
          },
          less = {
            validate = true
          },
          scss = {
            validate = true
          }
        },
        root_markers = { "package.json", ".git" },
        init_options = {
          provideFormatter = true
        },
        filetypes = { "css", "scss", "less" },
        cmd = { "vscode-css-language-server", "--stdio" }
      })
      vim.lsp.enable('cssls')




      -- Rust Analyzer is configured via rustaceanvim below
    end,
  },

  -- LSP Saga - Enhanced UI for LSP operations
  {
    "nvimdev/lspsaga.nvim",
    event = "LspAttach",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      require("lspsaga").setup({
        -- Lightbulb
        lightbulb = {
          enable = true,
          enable_in_insert = true,
          sign = true,
          sign_priority = 40,
          virtual_text = false,
        },
        -- Code action
        code_action = {
          num_shortcut = true,
          show_server_name = false,
          extend_gitsigns = false,
          keys = {
            quit = "<ESC>",
            exec = "<CR>",
          },
        },
        -- Finder
        finder = {
          max_height = 0.5,
          min_width = 30,
          force_max_height = false,
          keys = {
            jump_to = "p",
            expand_or_jump = "o",
            vsplit = "s",
            split = "i",
            tabe = "t",
            tabnew = "r",
            quit = { "q", "<ESC>" },
            close_in_preview = "<ESC>",
          },
        },
        -- Definition
        definition = {
          edit = "<C-c>o",
          vsplit = "<C-c>v",
          split = "<C-c>i",
          tabe = "<C-c>t",
          quit = "q",
        },
        -- Hover
        hover = {
          open_browser = "!chrome",
          open_link = "gx",
        },
        -- Rename
        rename = {
          quit = "<C-c>",
          exec = "<CR>",
          mark = "x",
          confirm = "<CR>",
          in_select = true,
        },
        -- Outline
        outline = {
          win_position = "right",
          win_with = "",
          win_width = 30,
          preview_width = 0.4,
          show_detail = true,
          auto_preview = true,
          auto_refresh = true,
          auto_close = true,
          close_after_jump = true,
          custom_sort = nil,
          keys = {
            jump = "o",
            expand_collapse = "u",
            quit = "q",
          },
        },
        -- Callhierarchy
        callhierarchy = {
          show_detail = false,
          keys = {
            edit = "e",
            vsplit = "s",
            split = "i",
            tabe = "t",
            jump = "o",
            quit = "q",
            expand_collapse = "u",
          },
        },
        -- Symbol in winbar
        symbol_in_winbar = {
          enable = true,
          separator = " 󰁔 ",
          hide_keyword = true,
          show_file = true,
          folder_level = 2,
          respect_root = false,
          color_mode = true,
        },
        -- UI
        ui = {
          theme = "round",
          border = "rounded",
          winblend = 0,
          expand = "󰁔",
          collapse = "󰁍",
          code_action = "󰌵",
          incoming = "󰏷 ",
          outgoing = "󰏻 ",
          hover = "󰘦 ",
          kind = {},
        },
      })
    end,
  },

  -- Rust Tools - rustaceanvim
  -- See: https://github.com/mrcjkb/rustaceanvim
  {
    "mrcjkb/rustaceanvim",
    version = "^5",
    ft = { "rust" },
    init = function()
      -- Configure rustaceanvim - must be set BEFORE plugin loads
      -- rustaceanvim automatically sets up rust-analyzer LSP
      vim.g.rustaceanvim = {
        server = {
          default_settings = {
            ["rust-analyzer"] = {
              checkOnSave = true,
              check = {
                command = "clippy",
              },
              inlayHints = {
                enabled = true,
              },
              cargo = {
                allFeatures = true,
              },
            },
          },
        },
        tools = {
          hover_actions = {
            auto_focus = true,
          },
        },
      }
    end,
  },

  {
    "pmizio/typescript-tools.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "neovim/nvim-lspconfig" },
    -- ft = { "typescript", "javascript", "javascriptreact", "typescriptreact" },
    config = function()
      require("typescript-tools").setup {
      }
    end,
  },

  -- ============================================================================
  -- TREESITTER
  -- ============================================================================

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "vim",
        "lua",
        "vimdoc",
        "python",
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
      auto_install = true,
      highlight = {
        additional_vim_regex_highlighting = true,
      },
      textsubjects = {
        enable = true,
        prev_selection = ",",
        keymaps = {
          ["."] = "textsubjects-smart",
          [";"] = "textsubjects-container-outer",
          ["i;"] = { "textsubjects-container-inner", desc = "Select inside containers" },
        },
      },
      textobjects = {
        select = {
          enable = true,
          lookahead = true,
          keymaps = {
            ["af"] = "@function.outer",
            ["if"] = "@function.inner",
            ["ac"] = "@class.outer",
            ["ic"] = { query = "@class.inner", desc = "Select inner part of a class region" },
            ["as"] = { query = "@scope", query_group = "locals", desc = "Select language scope" },
          },
          selection_modes = {
            ["@parameter.outer"] = "v",
            ["@function.outer"] = "V",
            ["@class.outer"] = "<c-v>",
          },
          include_surrounding_whitespace = true,
        },
      },
    },
  },

  {
    "RRethy/nvim-treesitter-textsubjects",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
  },

  {
    "windwp/nvim-ts-autotag",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require('nvim-ts-autotag').setup({
        aliases = {
          ["eruby"] = "html",
          ["erb"] = "html",
        }
      })
    end,
  },

  -- ============================================================================
  -- TELESCOPE
  -- ============================================================================

  {
    "nvim-telescope/telescope.nvim",
    tag = "0.1.8",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require "custom.telescope"
    end,
    lazy = false,
  },

  -- ============================================================================
  -- FILE MANAGEMENT
  -- ============================================================================

  {
    "stevearc/oil.nvim",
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

  -- ============================================================================
  -- EDITING ENHANCEMENTS
  -- ============================================================================

  { "tpope/vim-surround", lazy = false },
  { "tpope/vim-abolish",  lazy = false },

  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        rust = { "rustfmt" },
      },
    },
  },

  {
    "chrisgrieser/nvim-scissors",
    dependencies = { "nvim-telescope/telescope.nvim", "L3MON4D3/LuaSnip" },
    opts = {
      snippetDir = "~/.config/nvim/snippets",
    },
  },

  -- Multi-cursor support (like Cursor's multi-cursor)
  {
    "mg979/vim-visual-multi",
    lazy = false,
  },

  -- ============================================================================
  -- AI FEATURES
  -- ============================================================================

  -- Avante (AI chat) - Optional, comment out if not needed
  -- {
  --   "tjcages/avante",
  --   config = function()
  --     -- Avante will configure itself
  --   end,
  -- },

  -- ChatGPT
  {
    "jackMort/ChatGPT.nvim",
    event = "VeryLazy",
    config = function()
      require("chatgpt").setup({
        -- Add your ChatGPT config here if needed
      })
    end,
    dependencies = {
      "MunifTanjim/nui.nvim",
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim"
    }
  },

  -- ============================================================================
  -- DEBUGGING (DAP)
  -- ============================================================================

  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "theHamsta/nvim-dap-virtual-text",
    },
    config = function()
      local dap = require("dap")

      -- DAP keybindings
      vim.keymap.set("n", "<F5>", dap.continue, { desc = "Debug: Start/Continue" })
      vim.keymap.set("n", "<F1>", dap.step_into, { desc = "Debug: Step Into" })
      vim.keymap.set("n", "<F2>", dap.step_over, { desc = "Debug: Step Over" })
      vim.keymap.set("n", "<F3>", dap.step_out, { desc = "Debug: Step Out" })
      vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
      vim.keymap.set("n", "<leader>dB", function()
        dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
      end, { desc = "Debug: Set Breakpoint" })
      vim.keymap.set("n", "<leader>dr", dap.repl.open, { desc = "Debug: Open REPL" })
      vim.keymap.set("n", "<leader>dl", dap.run_last, { desc = "Debug: Run Last" })
    end,
  },

  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      dapui.setup()

      -- Auto-open/close DAP UI
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end
    end,
  },

  {
    "theHamsta/nvim-dap-virtual-text",
    dependencies = { "mfussenegger/nvim-dap" },
    config = function()
      require("nvim-dap-virtual-text").setup()
    end,
  },

  -- ============================================================================
  -- UI ENHANCEMENTS
  -- ============================================================================

  {
    "stevearc/dressing.nvim",
    opts = {},
    lazy = false,
  },

  {
    "folke/trouble.nvim",
    opts = {},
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

  {
    "stevearc/aerial.nvim",
    opts = {},
  },

  {
    "stevearc/qf_helper.nvim",
    opts = {},
  },

  {
    "kevinhwang91/nvim-ufo",
    dependencies = { "kevinhwang91/promise-async" },
    config = function()
      require("ufo").setup {
        provider_selector = function()
          return { "treesitter", "indent" }
        end,
      }
    end,
  },

  -- ============================================================================
  -- GIT
  -- ============================================================================

  { "tpope/vim-fugitive", lazy = false },
  { "tpope/vim-rails",    lazy = false },

  {
    "kdheepak/lazygit.nvim",
    cmd = {
      "LazyGit",
      "LazyGitConfig",
      "LazyGitCurrentFile",
      "LazyGitFilter",
      "LazyGitFilterCurrentFile",
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    keys = {
      { "<leader>lg", "<cmd>LazyGit<cr>", desc = "LazyGit" },
    },
  },

  -- ============================================================================
  -- SEARCH AND REPLACE
  -- ============================================================================

  {
    "nvim-pack/nvim-spectre",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require('spectre').setup()
    end,
  },

  -- ============================================================================
  -- PROJECT MANAGEMENT
  -- ============================================================================

  {
    "coffebar/neovim-project",
    opts = {
      projects = {
        "~/projects/*",
        "~/.config/*",
      },
    },
    init = function()
      vim.opt.sessionoptions:append "globals"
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
    "rmagatti/auto-session",
    lazy = false,
    opts = {
      suppressed_dirs = { "~/", "~/Projects", "~/Downloads", "/" },
    },
  },

  -- ============================================================================
  -- UTILITIES
  -- ============================================================================

  {
    "vuki656/package-info.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
  },

  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" }
  },

  {
    "echasnovski/mini.diff",
    config = function()
      local diff = require("mini.diff")
      diff.setup()
    end,
  },

  {
    "HakonHarnes/img-clip.nvim",
  },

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
    opts = {},
  },

  {
    "https://git.sr.ht/~swaits/scratch.nvim",
    lazy = true,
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

  -- ============================================================================
  -- WHICH-KEY
  -- ============================================================================

  {
    "folke/which-key.nvim",
    lazy = false,
    config = function()
      require("which-key").setup({})
    end,
  },
}
