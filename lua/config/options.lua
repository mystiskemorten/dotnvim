local opt = vim.opt

-- Carried over from LazyVim's defaults.
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.scrolloff = 4
opt.smoothscroll = true -- scroll wrapped lines by screen row; smooth scrolling stutters without it
opt.smartindent = true
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.undofile = true
opt.ignorecase = true
opt.smartcase = true
opt.splitright = true
opt.splitbelow = true
opt.laststatus = 3
opt.conceallevel = 2
-- Over SSH, leave the clipboard alone so OSC 52 copying works (as LazyVim does).
opt.clipboard = vim.env.SSH_CONNECTION and "" or "unnamedplus"

-- Keep the look and feel from LazyVim.
opt.cursorline = true
opt.wrap = false
opt.showmode = false -- lualine shows the mode
opt.timeoutlen = 300 -- how fast which-key pops up
opt.confirm = true -- ask to save instead of failing on :q
opt.shortmess:append({ I = true }) -- empty start screen, no intro message
opt.fillchars = { eob = " ", diff = "╱" } -- no ~ after the end of the buffer; LazyVim's diff filler

-- Your own.
opt.background = "light"
opt.colorcolumn = "+1"
opt.textwidth = 80
opt.cmdheight = 0
