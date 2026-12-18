# dotnvim

My Neovim config. Needs Neovim 0.12 or newer: plugins are installed by the
built-in `vim.pack`, with versions pinned in `nvim-pack-lock.json`.

- `init.lua` loads `lua/config/` (options, keymaps, autocmds, LSP, plugins).
- `lua/config/plugins.lua` lists every plugin; each has its setup in `lua/plugins/`.
- `ftplugin/java.lua` starts jdtls for Maven projects.
- `<leader>l` reviews plugin updates; the statusline shows how many there are.

Earlier history (before the switch away from LazyVim) is kept in the git log.

Some defaults are adapted from [LazyVim](https://github.com/LazyVim/LazyVim),
and the `s` jump is inspired by [flash.nvim](https://github.com/folke/flash.nvim).
Both are Apache-2.0, like this repo (see `LICENSE`).
