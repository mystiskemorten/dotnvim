-- Leader keys must be set before any mapping is made.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.plugins")
require("config.lsp")
require("config.keymaps")
require("config.autocmds")
