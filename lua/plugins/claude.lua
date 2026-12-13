-- brygga lets Claude Code use Neovim as its IDE (/ide in claude). Claude
-- sees your visual selection on its own; <leader>as also adds it to the
-- prompt as an @-mention.
require("brygga").setup()

vim.keymap.set("n", "<leader>as", "<cmd>Brygga send<cr>", { desc = "Send File to Claude" })
vim.keymap.set("x", "<leader>as", ":Brygga send<cr>", { desc = "Send Selection to Claude" })
