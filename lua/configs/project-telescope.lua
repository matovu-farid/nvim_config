local M = {}

-- Project type detection patterns
local project_patterns = {
  typescript = {
    files = { "package.json", "tsconfig.json", "next.config.js", "next.config.ts" },
    patterns = { "*.ts", "*.tsx" },
    name = "TypeScript"
  },
  go = {
    files = { "go.mod", "go.sum", "main.go" },
    patterns = { "*.go" },
    name = "Go"
  },
  python = {
    files = { "requirements.txt", "pyproject.toml", "setup.py", "Pipfile" },
    patterns = { "*.py", "*.pyi" },
    name = "Python"
  },
  rust = {
    files = { "Cargo.toml", "Cargo.lock" },
    patterns = { "*.rs" },
    name = "Rust"
  },
  java = {
    files = { "pom.xml", "build.gradle", "build.gradle.kts" },
    patterns = { "*.java" },
    name = "Java"
  },
  lua = {
    files = { "init.lua", "lua/" },
    patterns = { "*.lua" },
    name = "Lua"
  },
  javascript = {
    files = { "package.json" },
    patterns = { "*.js", "*.jsx", "*.mjs", "*.cjs" },
    name = "JavaScript"
  },
  vue = {
    files = { "vue.config.js", "nuxt.config.js", "nuxt.config.ts" },
    patterns = { "*.vue", "*.ts", "*.tsx" },
    name = "Vue"
  },
  react = {
    files = { "package.json" },
    patterns = { "*.jsx", "*.tsx", "*.js", "*.ts" },
    name = "React"
  }
}

-- Get the project root directory
local function get_project_root()
  -- Start from the current working directory, not the buffer's directory
  local current_dir = vim.fn.getcwd()
  
  -- Try to find project root by looking for common project files
  local markers = { ".git", "package.json", "go.mod", "Cargo.toml", "pom.xml", "setup.py", "requirements.txt" }
  
  for _, marker in ipairs(markers) do
    -- For .git, look for the directory itself
    if marker == ".git" then
      local root = vim.fn.finddir(marker, current_dir .. ";")
      if root ~= "" then
        return vim.fn.fnamemodify(root, ":h")
      end
    else
      -- For other markers, look for files
      local root = vim.fn.findfile(marker, current_dir .. ";")
      if root ~= "" then
        return vim.fn.fnamemodify(root, ":h")
      end
    end
  end
  
  -- Fallback to current working directory
  return current_dir
end

-- Detect project type based on files in the project
local function detect_project_type()
  local project_root = get_project_root()
  
  for project_type, config in pairs(project_patterns) do
    for _, file in ipairs(config.files) do
      local file_path = vim.fn.glob(project_root .. "/" .. file)
      if file_path ~= "" then
        return project_type, config
      end
    end
  end
  
  return nil, nil
end

-- Get project-specific config file path
local function get_project_config_path()
  local project_root = get_project_root()
  return project_root .. "/.nvim-telescope-config.json"
end

-- Load project-specific configuration
local function load_project_config()
  local config_path = get_project_config_path()
  local file = io.open(config_path, "r")
  
  if file then
    local content = file:read("*all")
    file:close()
    
    local success, config = pcall(vim.json.decode, content)
    if success and config then
      return config
    end
  end
  
  return {}
end

-- Save project-specific configuration
local function save_project_config(config)
  local config_path = get_project_config_path()
  local file = io.open(config_path, "w")
  
  if file then
    local content = vim.json.encode(config)
    file:write(content)
    file:close()
    return true
  end
  
  return false
end

-- Get file patterns for current project
function M.get_project_file_patterns()
  local config = load_project_config()
  
  -- Check if custom patterns are set
  if config.custom_patterns and #config.custom_patterns > 0 then
    return config.custom_patterns, "custom"
  end
  
  -- Try to detect project type
  local project_type, project_config = detect_project_type()
  if project_type and project_config then
    return project_config.patterns, project_type
  end
  
  -- Fallback to all files
  return {}, "all"
end

-- Set custom file patterns for current project
function M.set_custom_patterns(patterns)
  local config = load_project_config()
  config.custom_patterns = patterns
  config.project_type = "custom"
  
  if save_project_config(config) then
    vim.notify("Custom file patterns saved for this project: " .. table.concat(patterns, ", "), vim.log.levels.INFO)
  else
    vim.notify("Failed to save custom file patterns", vim.log.levels.ERROR)
  end
end

-- Clear custom patterns and use auto-detection
function M.clear_custom_patterns()
  local config_path = get_project_config_path()
  os.remove(config_path)
  vim.notify("Custom patterns cleared. Using auto-detection.", vim.log.levels.INFO)
end

-- Show current project configuration
function M.show_project_config()
  local patterns, type_name = M.get_project_file_patterns()
  local project_root = get_project_root()
  
  local message = string.format(
    "Project: %s\nType: %s\nPatterns: %s",
    vim.fn.fnamemodify(project_root, ":t"),
    type_name,
    #patterns > 0 and table.concat(patterns, ", ") or "all files"
  )
  
  vim.notify(message, vim.log.levels.INFO)
end

-- Create Telescope find_files function with project-specific patterns
function M.find_files()
  local patterns, _ = M.get_project_file_patterns()
  local project_root = get_project_root()
  
  local opts = {
    cwd = project_root,
    -- Use modern file finding with better performance
    file_ignore_patterns = {
      "%.git/",
      "node_modules/",
      "%.cache/",
      "%.tmp/",
      "%.log",
    },
  }
  
  -- Check if fd is available for better performance
  local has_fd = vim.fn.executable('fd') == 1
  
  if has_fd then
    -- Use fd if available (respects .gitignore by default)
    opts.find_command = { 'fd', '--type', 'f', '--hidden', '--follow', '--exclude', '.git' }
    
    if #patterns > 0 then
      -- Add file pattern filters for fd
      local extensions = {}
      for _, pattern in ipairs(patterns) do
        -- Extract extension from pattern (e.g., "*.ts" -> "ts")
        local ext = pattern:match("%*%.(.+)")
        if ext then
          table.insert(extensions, "-e")
          table.insert(extensions, ext)
        end
      end
      
      if #extensions > 0 then
        opts.find_command = { 'fd', '--type', 'f', '--hidden', '--follow', '--exclude', '.git' }
        for _, ext in ipairs(extensions) do
          table.insert(opts.find_command, ext)
        end
        opts.prompt_title = "Project Files (" .. table.concat(patterns, ", ") .. ")"
      end
    end
  else
    -- Fallback to rg if fd is not available
    opts.find_command = { 'rg', '--files', '--hidden', '--follow', '--glob', '!.git' }
  end
  
  require("telescope.builtin").find_files(opts)
end

-- Create Telescope live_grep function with project-specific patterns
function M.live_grep()
  local patterns, _ = M.get_project_file_patterns()
  local project_root = get_project_root()
  
  local opts = {
    cwd = project_root,
    -- Modern grep arguments with better performance
    additional_args = function()
      return { 
        "--hidden", 
        "--follow", 
        "--glob", "!.git/",
        "--glob", "!node_modules/",
        "--glob", "!%.cache/",
        "--glob", "!%.tmp/",
        "--glob", "!%.log"
      }
    end,
    -- Use modern file ignore patterns
    file_ignore_patterns = {
      "%.git/",
      "node_modules/",
      "%.cache/",
      "%.tmp/",
      "%.log",
    },
  }
  
  if #patterns > 0 then
    -- Add glob patterns for ripgrep
    opts.additional_args = function()
      local args = { 
        "--hidden", 
        "--follow", 
        "--glob", "!.git/",
        "--glob", "!node_modules/",
        "--glob", "!%.cache/",
        "--glob", "!%.tmp/",
        "--glob", "!%.log"
      }
      for _, pattern in ipairs(patterns) do
        table.insert(args, "--glob")
        table.insert(args, pattern)
      end
      return args
    end
    opts.prompt_title = "Grep in Project Files (" .. table.concat(patterns, ", ") .. ")"
  end
  
  require("telescope.builtin").live_grep(opts)
end

-- Interactive pattern selection
function M.set_patterns_interactive()
  local patterns, current_type = M.get_project_file_patterns()
  
  -- Show current patterns
  local current_patterns_str = #patterns > 0 and table.concat(patterns, ", ") or "all files"
  vim.ui.input({
    prompt = string.format("Current patterns (%s): ", current_patterns_str),
    default = table.concat(patterns, ", ")
  }, function(input)
    if input and input ~= "" then
      -- Parse comma-separated patterns
      local new_patterns = {}
      for pattern in input:gmatch("([^,]+)") do
        pattern = pattern:match("^%s*(.-)%s*$") -- trim whitespace
        if pattern ~= "" then
          table.insert(new_patterns, pattern)
        end
      end
      
      if #new_patterns > 0 then
        M.set_custom_patterns(new_patterns)
      else
        vim.notify("No valid patterns provided", vim.log.levels.WARN)
      end
    end
  end)
end

-- Quick pattern presets
function M.set_typescript_patterns()
  M.set_custom_patterns({ "*.ts", "*.tsx" })
end

function M.set_go_patterns()
  M.set_custom_patterns({ "*.go" })
end

function M.set_python_patterns()
  M.set_custom_patterns({ "*.py", "*.pyi" })
end

function M.set_rust_patterns()
  M.set_custom_patterns({ "*.rs" })
end

function M.set_java_patterns()
  M.set_custom_patterns({ "*.java" })
end

function M.set_javascript_patterns()
  M.set_custom_patterns({ "*.js", "*.jsx", "*.mjs", "*.cjs" })
end

-- Get the current project root (exposed for external use)
function M.get_root()
  return get_project_root()
end

-- Command to show current project root
function M.show_project_root()
  local root = get_project_root()
  vim.notify("Project Root: " .. root, vim.log.levels.INFO)
end

return M
