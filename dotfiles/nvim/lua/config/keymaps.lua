local map = vim.keymap.set
local defaults = { noremap = true, silent = true }

map({ "n", "v" }, "<Space>", "<Nop>", defaults)

map("n", "<leader>w", "<cmd>write<cr>", defaults)
map("n", "<leader>W", "<cmd>wall<cr>", defaults)
map("n", "<leader>q", "<cmd>confirm q<cr>", defaults)
map("n", "<leader>Q", "<cmd>confirm qall<cr>", defaults)
map("n", "<leader>sv", "<cmd>source $MYVIMRC<cr>", defaults)
map("n", "<leader>h", "<cmd>nohlsearch<cr>", defaults)

map("n", "<leader>bd", "<cmd>bdelete<cr>", defaults)
map("n", "<leader>bo", "<cmd>%bd|e#|bd#<cr>", defaults)
map("n", "<leader>bn", "<cmd>bnext<cr>", defaults)
map("n", "<leader>bp", "<cmd>bprevious<cr>", defaults)

map("n", "<leader>cd", "<cmd>lcd %:p:h<cr>", defaults)
map("n", "<leader>cl", "<cmd>Lazy<cr>", defaults)
map("n", "<leader>cm", "<cmd>Mason<cr>", defaults)
map("n", "<leader>ck", "<cmd>checkhealth<cr>", defaults)

map("n", "[d", vim.diagnostic.goto_prev, defaults)
map("n", "]d", vim.diagnostic.goto_next, defaults)
map("n", "<leader>dd", vim.diagnostic.open_float, defaults)
map("n", "<leader>dq", vim.diagnostic.setloclist, defaults)

-- Keep cursor centered on half-page jumps / search results
map("n", "<C-d>", "<C-d>zz", defaults)
map("n", "<C-u>", "<C-u>zz", defaults)
map("n", "n", "nzzzv", defaults)
map("n", "N", "Nzzzv", defaults)

-- Quick save/quit from terminal mode
map("t", "<Esc>", [[<C-\><C-n>]], defaults)
map("t", "<C-h>", [[<Cmd>wincmd h<CR>]], defaults)
map("t", "<C-j>", [[<Cmd>wincmd j<CR>]], defaults)
map("t", "<C-k>", [[<Cmd>wincmd k<CR>]], defaults)
map("t", "<C-l>", [[<Cmd>wincmd l<CR>]], defaults)
