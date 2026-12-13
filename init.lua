-- Detect filetypes before our own autocmds are registered, so BufReadPost
-- callbacks (lint, last position) already see the right 'filetype'.
vim.cmd("filetype plugin indent on")

-- Leader keys must be set before any mapping is made.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.plugins")
require("config.lsp")
require("config.keymaps")
require("config.autocmds")
