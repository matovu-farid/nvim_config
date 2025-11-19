local function showTscErrorFiles()
  -- Run the TypeScript compilation check asynchronously with jobstart
  vim.fn.jobstart("npx tsc --noEmit | awk -F ':' '{print $1}' | awk -F '(' '{print $1}' | ggrep src | uniq", {
    stdout_buffered = true,
    on_stdout = function(_, data)
      if data then
        -- Remove empty lines
        local filtered = vim.tbl_filter(function(line)
          return line ~= ""
        end, data)

        -- Update the quickfix list
        vim.schedule(function()
          local items = {}
          for _, line in ipairs(filtered) do
            table.insert(items, { filename = line })
          end
          vim.fn.setqflist({}, "r", { items = items, title = "TSC Error Files" })
          vim.cmd "copen"
        end)
      end
    end,
    on_stderr = function(_, data)
      -- Handle errors if necessary
      if data then
        print("Error: ", table.concat(data, "\n"))
      end
    end,
    on_exit = function()
      -- You can add any cleanup code here if needed
    end,
  })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "typescript", "typescriptreact" },
  callback = function()
    vim.keymap.set(
      { "n" },
      "<leader>ts",
      showTscErrorFiles,
      { noremap = true, silent = true, desc = "Show tsc error files" }
    )
  end,
})
