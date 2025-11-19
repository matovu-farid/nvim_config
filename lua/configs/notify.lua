local M = {}

local function window_border(win)
  if not win or not vim.api.nvim_win_is_valid(win) then
    return
  end

  vim.api.nvim_win_set_config(win, {
    border = "rounded",
  })
end

local function telescope_notify_picker()
  local ok, telescope = pcall(require, "telescope")
  if not ok then
    vim.notify("Telescope is not available", vim.log.levels.WARN, { title = "notify" })
    return
  end

  local loaded = pcall(telescope.load_extension, "notify")
  if not loaded then
    vim.notify("telescope-notify extension failed to load", vim.log.levels.ERROR, { title = "notify" })
    return
  end

  telescope.extensions.notify.notify()
end

local function severity_from_lsp(level)
  local protocol = vim.lsp.protocol
  if not protocol then
    return vim.log.levels.INFO
  end

  if level == protocol.MessageType.Error then
    return vim.log.levels.ERROR
  elseif level == protocol.MessageType.Warning then
    return vim.log.levels.WARN
  elseif level == protocol.MessageType.Info then
    return vim.log.levels.INFO
  elseif level == protocol.MessageType.Log then
    return vim.log.levels.DEBUG
  end

  return vim.log.levels.INFO
end

function M.setup(opts)
  local notify = require("notify")

  notify.setup(vim.tbl_deep_extend("force", {
    fps = 60,
    stages = "fade_in_slide_out",
    timeout = 4000,
    render = "wrapped-compact",
    top_down = false,
    background_colour = "#1f1f28",
    max_width = function()
      return math.floor(vim.o.columns * 0.45)
    end,
    max_height = function()
      return math.floor(vim.o.lines * 0.4)
    end,
    on_open = window_border,
  }, opts or {}))

  vim.notify = notify

  -- Improve LSP messages that use vim.notify under the hood.
  vim.lsp.handlers["window/showMessage"] = function(_, result, ctx)
    local client = vim.lsp.get_client_by_id(ctx.client_id)
    local lvl = severity_from_lsp(result.type)
    local title = client and (client.name .. " message") or "LSP message"
    notify(result.message, lvl, { title = title })
  end

  vim.lsp.handlers["window/logMessage"] = function(_, result, ctx)
    local client = vim.lsp.get_client_by_id(ctx.client_id)
    local lvl = severity_from_lsp(result.type)
    local title = client and (client.name .. " log") or "LSP log"
    notify(result.message, lvl, { title = title, timeout = 2500 })
  end

  local wk_ok, wk = pcall(require, "which-key")
  if wk_ok then
    wk.add({
      { "<leader>u",  group = "UI" },
      { "<leader>un", function()
        notify.dismiss({ silent = true, pending = true })
      end, desc = "Dismiss notifications" },
      { "<leader>uh", telescope_notify_picker, desc = "Notification history" },
    })
  else
    local map = vim.keymap.set
    map("n", "<leader>un", function()
      notify.dismiss({ silent = true, pending = true })
    end, { desc = "Dismiss notifications" })
    map("n", "<leader>uh", telescope_notify_picker, { desc = "Notification history" })
  end

  -- Auto-dismiss notifications when leaving Neovim to keep state clean.
  vim.api.nvim_create_autocmd("VimLeavePre", {
    callback = function()
      notify.dismiss({ silent = true, pending = true })
    end,
  })
end

return M


