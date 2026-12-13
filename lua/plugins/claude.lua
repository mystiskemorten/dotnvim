-- brygga: lets Claude Code use Neovim as its IDE (/ide).
require("brygga").setup()

-- 99
local ninety_nine = require("99")

ninety_nine.setup({
  md_files = {
    "AGENT.md",
    "CLAUDE.md",
  },
  provider = ninety_nine.Providers.ClaudeCodeProvider,
  model = "claude-sonnet-4-5",
  tmp_dir = "./tmp99",
})

vim.keymap.set("n", "<leader>9s", ninety_nine.search, { desc = "99 Search" })
vim.keymap.set("n", "<leader>9x", ninety_nine.stop_all_requests, { desc = "99 Stop Requests" })
vim.keymap.set("v", "<leader>9v", ninety_nine.visual, { desc = "99 Visual" })
