local opt = vim.opt

opt.termguicolors = true
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.colorcolumn = "0"
opt.signcolumn = "yes"
opt.cmdheight = 1
opt.laststatus = 3
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.linebreak = true
opt.breakindent = true
opt.showmode = false
opt.fillchars = {
  fold = " ",
  foldopen = "▾",
  foldclose = "▸",
  foldsep = " ",
  diff = "╱",
  stl = " ",
}
opt.list = true
opt.listchars = {
  tab = "» ",
  extends = "›",
  precedes = "‹",
  trail = "·",
  nbsp = "␣",
}
opt.expandtab = true
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.smartindent = true
opt.autoindent = true
opt.smartcase = true
opt.ignorecase = true
opt.infercase = true
opt.inccommand = "split"
opt.swapfile = false
opt.undofile = true
opt.backup = false
opt.writebackup = false
opt.updatetime = 200
opt.timeoutlen = 400
opt.mouse = "a"
opt.pumheight = 14
opt.splitbelow = true
opt.splitright = true
opt.hlsearch = true
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true
opt.conceallevel = 2
opt.concealcursor = "niv"
opt.completeopt = { "menu", "menuone", "noselect" }
opt.sessionoptions = {
  "buffers",
  "curdir",
  "folds",
  "globals",
  "tabpages",
  "winsize",
}

vim.opt.shortmess:append("sI")
vim.opt.formatoptions:remove({ "o" })
