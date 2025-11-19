local map = vim.keymap.set

map("n", "<leader>rr", "<cmd>!cargo run<cr>", { desc = "Cargo run" })
map("n", "<leader>rb", "<cmd>!cargo build<cr>", { desc = "Cargo build" })
map("n", "<leader>rt", "<cmd>!cargo test<cr>", { desc = "Cargo test" })
map("n", "<leader>rc", "<cmd>!cargo check<cr>", { desc = "Cargo check" })
map("n", "<leader>rf", "<cmd>!cargo fmt<cr>", { desc = "Cargo format" })
map("n", "<leader>rl", "<cmd>!cargo clippy<cr>", { desc = "Cargo clippy" })
