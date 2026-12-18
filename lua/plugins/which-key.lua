-- Some defaults adapted from LazyVim (https://github.com/LazyVim/LazyVim, Apache-2.0).

local which_key = require("which-key")

which_key.setup({ preset = "helix" })

which_key.add({
  { "<leader>a", group = "ai (claude)" },
  { "<leader>b", group = "buffer" },
  { "<leader>c", group = "code" },
  { "<leader>f", group = "file/find" },
  { "<leader>g", group = "git" },
  { "<leader>gh", group = "hunks" },
  { "<leader>q", group = "quit" },
  { "<leader>r", group = "replace" },
  { "<leader>s", group = "search" },
  { "<leader>u", group = "ui" },
  { "<leader>x", group = "quickfix" },
})
