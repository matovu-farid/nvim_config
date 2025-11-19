local Job = require "plenary.job"
local json = vim.json
local os = require "os"

local pid_file = "backgroundCommands.json" -- Change to your preferred location
local function run_background_command()
  vim.ui.input({ prompt = "Enter the command to run: " }, function(command)
    if not command or command == "" then
      print "No command provided."
      return
    end

    vim.ui.input({ prompt = "Enter a key for this command: " }, function(key)
      if not key or key == "" then
        print "No key provided."
        return
      end

      local project_dir = vim.fn.getcwd()

      Job:new({
        command = "sh",
        args = { "-c", command },
        cwd = project_dir,
        on_start = function()
          print("Starting command: " .. command)
        end,
        on_exit = function(j)
          local pid = j.pid
          local data = {}

          -- Read existing data
          local file = io.open(pid_file, "r")
          if file then
            local content = file:read "*a"
            data = json.decode(content) or {}
            file:close()
          end

          -- Add new process
          data[key] = { pid = pid, command = command, project_dir = project_dir }

          -- Write updated data
          file = io.open(pid_file, "w")
          if file ~= nil then
            file:write(json.encode(data))
            file:close()

            print("Process started with PID: " .. pid)
          end
        end,
      }):start()
    end)
  end)
end

vim.api.nvim_create_user_command("RunBgCmd", run_background_command, {})

local function kill_process()
  vim.ui.input({ prompt = "Enter the key of the command to kill: " }, function(key)
    if not key or key == "" then
      print "No key provided."
      return
    end

    local file = io.open(pid_file, "r")
    if not file then
      print "No running processes found."
      return
    end

    local data = json.decode(file:read "*a")
    file:close()

    local process_info = data[key]
    if not process_info then
      print("No running process found for key: " .. key)
      return
    end

    local pid = process_info.pid
    os.execute("kill -9 " .. pid)
    data[key] = nil

    -- Write updated data
    file = io.open(pid_file, "w")
    file:write(json.encode(data))
    file:close()

    print("Process with PID " .. pid .. " stopped.")
  end)
end

vim.api.nvim_create_user_command("KillBgCmd", kill_process, {})
local telescope = require "telescope"
local actions = require "telescope.actions"

local function list_background_commands()
  local file = io.open(pid_file, "r")
  if not file then
    print "No running processes found."
    return
  end

  local data = json.decode(file:read "*a")
  file:close()

  local items = {}
  for key, process in pairs(data) do
    table.insert(items, key .. ": " .. process.command .. " (PID: " .. process.pid .. ")")
  end

  telescope.pickers
    .new({}, {
      prompt_title = "Background Commands",
      finder = telescope.finders.new_table { results = items },
      sorter = telescope.config.sorters.get_generic_fuzzy_sorter(),
      attach_mappings = function(_, map)
        map("i", "<CR>", function(prompt_bufnr)
          actions.close(prompt_bufnr)
        end)
        return true
      end,
    })
    :find()
end

vim.api.nvim_create_user_command("ListBgCmds", list_background_commands, {})
