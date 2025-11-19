local map = vim.keymap.set

map("n", "<leader>rr", "<cmd>!cargo run<cr>", { desc = "Cargo run" })
map("n", "<leader>rb", "<cmd>!cargo build<cr>", { desc = "Cargo build" })
map("n", "<leader>rt", "<cmd>!cargo test<cr>", { desc = "Cargo test" })
map("n", "<leader>rc", "<cmd>!cargo check<cr>", { desc = "Cargo check" })
map("n", "<leader>rf", "<cmd>!cargo fmt<cr>", { desc = "Cargo format" })
map("n", "<leader>rl", "<cmd>!cargo clippy<cr>", { desc = "Cargo clippy" })

local bufnr = vim.api.nvim_get_current_buf()
vim.keymap.set(
  "n",
  "<leader>a",
  function()
    vim.cmd.RustLsp('codeAction') -- supports rust-analyzer's grouping
    -- or vim.lsp.buf.codeAction() if you don't want grouping.
  end,
  { silent = true, buffer = bufnr }
)
vim.keymap.set(
  "n",
  "K", -- Override Neovim's built-in hover keymap with rustaceanvim's hover actions
  function()
    vim.cmd.RustLsp({ 'hover', 'actions' })
  end,
  { silent = true, buffer = bufnr }
)
