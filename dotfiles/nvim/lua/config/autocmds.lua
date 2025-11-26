local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup

autocmd("TextYankPost", {
  group = augroup("highlight_yank", { clear = true }),
  callback = function()
    vim.highlight.on_yank({ higroup = "IncSearch", timeout = 120 })
  end,
})

autocmd("BufWritePre", {
  group = augroup("auto_create_dir", { clear = true }),
  callback = function(event)
    local fs = vim.uv or vim.loop
    local file = fs.fs_realpath(event.match) or event.match
    local dir = vim.fn.fnamemodify(file, ":p:h")
    if dir ~= "" and vim.fn.isdirectory(dir) == 0 then
      vim.fn.mkdir(dir, "p")
    end
  end,
})

autocmd("BufWritePre", {
  group = augroup("trim_trailing_whitespace", { clear = true }),
  pattern = { "*.lua", "*.ts", "*.tsx", "*.js", "*.jsx", "*.rb", "*.ex", "*.exs", "*.heex", "*.leex", "*.py", "*.rs", "*.go" },
  callback = function()
    local view = vim.fn.winsaveview()
    vim.cmd([[%s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

autocmd("FileType", {
  group = augroup("close_with_q", { clear = true }),
  pattern = {
    "qf",
    "help",
    "man",
    "lspinfo",
    "spectre_panel",
    "startuptime",
    "tsplayground",
    "dap-float",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true })
  end,
})

autocmd("FileType", {
  group = augroup("indent_settings", { clear = true }),
  pattern = { "lua", "ruby", "elixir", "erlang", "heex", "leex", "eelixir", "javascript", "typescript", "typescript.tsx", "typescriptreact", "javascriptreact", "json", "yaml" },
  callback = function()
    vim.bo.shiftwidth = 2
    vim.bo.tabstop = 2
    vim.bo.softtabstop = 2
  end,
})

autocmd("FileType", {
  group = augroup("bigger_indent", { clear = true }),
  pattern = { "python", "go", "rust" },
  callback = function()
    vim.bo.shiftwidth = 4
    vim.bo.tabstop = 4
    vim.bo.softtabstop = 4
  end,
})

autocmd("VimResized", {
  group = augroup("resize_splits", { clear = true }),
  callback = function()
    vim.cmd("tabdo wincmd =")
  end,
})

-- Auto-open Neo-tree when opening a directory
autocmd("VimEnter", {
  group = augroup("neotree_auto_open", { clear = true }),
  callback = function(data)
    -- Check if the buffer is a directory
    local directory = vim.fn.isdirectory(data.file) == 1

    if directory then
      -- Change to the directory
      vim.cmd.cd(data.file)
      -- Open Neo-tree
      require("neo-tree.command").execute({ action = "show" })
    end
  end,
})
