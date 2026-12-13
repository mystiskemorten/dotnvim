local which_key = require("which-key")

which_key.setup({ preset = "helix" })

which_key.add({
  { "<leader>9", group = "99" },
  { "<leader>b", group = "buffer" },
  { "<leader>c", group = "code" },
  { "<leader>f", group = "file/find" },
  { "<leader>g", group = "git" },
  { "<leader>q", group = "quit" },
  { "<leader>r", group = "replace" },
  { "<leader>s", group = "search" },
  { "<leader>u", group = "ui" },
  { "<leader>x", group = "quickfix" },
})
