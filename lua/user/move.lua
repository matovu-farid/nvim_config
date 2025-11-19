-- local lines
local lastPath = ""
local function move()
  vim.ui.input({ prompt = "Enter file path", completion = "file", default = lastPath }, function(path)
    if not path or path == "" then
      print "No path provided."
      return
    end
    local vstart = vim.fn.getpos "'<"

    local vend = vim.fn.getpos "'>"

    local line_start = vstart[2]
    local line_end = vend[2]

    -- or use api.nvim_buf_get_lines
    local lines = vim.api.nvim_buf_get_lines(0, line_start - 1, line_end, false)

    vim.cmd("edit " .. path)
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    lastPath = path
  end)
end

-- vim.keymap.set({  "v" }, "<leader>mv", move, { noremap = true, silent = true, desc="Move selected lines to file"})

local lastComponentPath = ""
local function moveReactComponent()
  vim.ui.input({ prompt = "Enter file path", completion = "file", default = lastComponentPath }, function(path)
    if not path or path == "" then
      print "No path provided."
      return
    end
    -- component name is by default the last part of the path without the extension
    local defaultName = path:match("([^/]+)$"):match "(.+)%..+"
    vim.ui.input({ prompt = "Enter component name", default = defaultName }, function(componentName)
      local vstart = vim.fn.getpos "'<"

      local vend = vim.fn.getpos "'>"

      local line_start = vstart[2]
      local line_end = vend[2]

      -- write exported componenn function
      local lines = vim.api.nvim_buf_get_lines(0, line_start - 1, line_end, false)
      local componentFunction = "export const " .. componentName .. " = () => {\n"
      componentFunction = componentFunction .. "  return (\n"
      for i, line in ipairs(lines) do
        componentFunction = componentFunction .. "" .. line .. "\n"
      end
      componentFunction = componentFunction .. ")\n"
      componentFunction = componentFunction .. "}\n"
      local componentFunctionLines = vim.split(componentFunction, "\n")
      vim.cmd("edit " .. path)
      vim.api.nvim_buf_set_lines(0, 0, -1, false, componentFunctionLines)
      lastComponentPath = path
    end)
  end)
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "javascriptreact", "typescriptreact" },
  callback = function()
    vim.keymap.set(
      { "v" },
      "<leader>mc",
      moveReactComponent,
      { noremap = true, silent = true, desc = "Move selected lines to react component" }
    )
  end,
})

-- Add move hint to to <leader>m
local which_key = require "which-key"
which_key.add({
  { "<leader>m", group = "Move", mode = "v" },
  { "<leader>mv", move, desc = "Move selected lines", mode = "v" },
})
