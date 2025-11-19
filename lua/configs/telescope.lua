local telescope = require "telescope"

telescope.setup {
  defaults = {
    mappings = {
      i = {
        ["<C-j>"] = require("telescope.actions").cycle_history_next,
        ["<C-k>"] = require("telescope.actions").cycle_history_prev,
      },
    },
    path_display = { "smart", "truncate" },
    dynamic_preview_title = true,
    selection_strategy = "reset",
    layout_strategy = "horizontal",
    layout_config = {
      width = 0.87,
      height = 0.87,
      horizontal = {
        prompt_position = "bottom",
        preview_width = 0.55,
        results_width = 0.8,
      },
      vertical = {
        mirror = false,
      },
    },
    -- Modern vimgrep arguments with better performance
    vimgrep_arguments = {
      "rg",
      "--color=never",
      "--no-heading",
      "--with-filename",
      "--line-number",
      "--column",
      "--smart-case",
      "--hidden",
      "--follow",
      "--glob=!.git/",
      "--glob=!node_modules/",
      "--glob=!.git/",
    },
    -- Use modern file finding with better performance
    file_ignore_patterns = {
      "%.git/",
      "node_modules/",
      "%.cache/",
      "%.tmp/",
      "%.log",
    },
  },
  pickers = {
    find_files = {
      -- Use fd for better performance and .gitignore respect
      find_command = { "fd", "--type", "f", "--hidden", "--follow", "--exclude", ".git" },
      -- Modern file patterns
      file_ignore_patterns = {
        "%.git/",
        "node_modules/",
        "%.cache/",
        "%.tmp/",
        "%.log",
      },
    },
    live_grep = {
      -- Use modern grep arguments
      additional_args = function()
        return { "--hidden", "--follow", "--glob", "!.git/", "--glob", "!node_modules/" }
      end,
    },
  },
  extensions = {
    -- Enable any extensions you might be using
  },
}
