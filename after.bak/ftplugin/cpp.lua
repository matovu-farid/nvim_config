local current_file = vim.fn.expand "%:t"
local map = vim.keymap.set
function CreateFloatingWindow(content)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(content, "\n"))

  local width = math.floor(vim.o.columns * 0.6)
  local height = math.floor(vim.o.lines * 0.6)
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  local opts = {
    style = "minimal",
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    border = "single",
  }

  vim.api.nvim_open_win(buf, true, opts)
end
local on_exit = function(obj)
  print("Exit Code:", obj.code)

  vim.schedule(function()
    if obj.code == 0 then
      print "Success"
      CreateFloatingWindow(obj.stdout)
    else
      print "Error"
      CreateFloatingWindow(obj.stderr)
    end
  end)
end

local function run_current_file()
  print "Running current file"

  -- Remove the space after "crun"
  vim.system({ "crun", current_file }, { text = true }, on_exit)
end

map("n", "<leader>x", run_current_file, { desc = "Run current file" })
