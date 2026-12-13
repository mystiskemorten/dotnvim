require("oil").setup({
  view_options = {
    show_hidden = true,
  },
  float = {
    padding = 5,
  },
  keymaps = {
    ["<leader>e"] = { "actions.close", mode = "n" },
    ["q"] = { "actions.close", mode = "n" },
    ["<leader>q"] = { "actions.close", mode = "n" },
    ["+"] = { "actions.parent", mode = "n" },
    ["?"] = { "actions.open_cwd", mode = "n" },
  },
})

vim.keymap.set("n", "<leader>e", "<cmd>Oil --float<cr>", { desc = "Explorer" })
vim.keymap.set("n", "-", "<cmd>Oil --float<cr>", { desc = "Explorer" })
