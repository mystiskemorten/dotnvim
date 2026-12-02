-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Trim space
vim.keymap.set("n", "J", "mzJ`z")

-- Jump p/down in file by 10 lines
-- vim.keymap.set("n", "<C-d>", "zz<C-d>")
-- vim.keymap.set("n", "<C-u>", "zz<C-u>")

-- Next and prev search result
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- Yank from position to end of line
vim.keymap.set("n", "Y", "yg$")

-- greatest remap ever
vim.keymap.set("x", "<leader>p", [["_dP]])

-- next greatest remap ever : asbjornHaland
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set("n", "<leader>Y", [["+Y]])

vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

-- chmod
vim.keymap.set("n", "<leader>fx", "<cmd>!chmod +x %<CR>", { silent = true })

-- Replace text
vim.keymap.set("n", "<leader>rw", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gc<Left><Left><Left>]], { desc = "Replace word" })
vim.keymap.set("v", "<leader>rc", [["hy:%s/<C-r>h//gc<Left><Left><Left>]], { desc = "Replace text and confirm" })
vim.keymap.set("v", "<leader>ri", [["hy:%s/<C-r>h//gI<Left><Left><Left>]], { desc = "Replace text not confirm" })
vim.keymap.set("n", "<leader>rq", [[:cdo s/foo/bar/gI]], { desc = "Replace text in quicklist" })

-- change keymaps due to norwegian keyboard layout
vim.keymap.set("n", "<leader>|", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
vim.keymap.set("n", "<leader>+", "<C-W>s", { desc = "Split window below", remap = true })
vim.keymap.set("n", "<leader>å", "<C-W>v", { desc = "Split window right", remap = true })

local copy_reference = function()
  -- Get current buffer's filename relative to the project root
  local filepath = vim.fn.fnamemodify(vim.fn.expand("%"), ":~:.")
  -- Get the current line number
  local lineno = vim.api.nvim_win_get_cursor(0)[1]

  -- Construct the reference string
  local reference = filepath .. ":" .. lineno

  -- Copy the reference to the clipboard
  vim.fn.setreg("+", reference)

  -- Optionally, print the reference
  print(reference)
end

-- Map the function to a key combination
vim.keymap.set("n", "<leader>fy", copy_reference, { noremap = true, silent = true })

vim.keymap.set("n", "<leader>-", LazyVim.pick("live_grep"), { desc = "Grep (Root Dir)" })

vim.keymap.set("n", "<C-f>", "<cmd>silent !tmux neww tmux-sessionizer<CR>")
vim.keymap.set("n", "<M-1>", "<cmd>silent !tmux neww tmux-session-jump 1<CR>")
vim.keymap.set("n", "<M-2>", "<cmd>silent !tmux neww tmux-session-jump 2<CR>")
vim.keymap.set("n", "<M-3>", "<cmd>silent !tmux neww tmux-session-jump 3<CR>")
vim.keymap.set("n", "<M-4>", "<cmd>silent !tmux neww tmux-session-jump 4<CR>")

local function git(args)
  local out = vim.fn.systemlist(args)
  return vim.v.shell_error == 0 and out[1] or nil
end

local function current_branch()
  return git("git branch --show-current")
end

local function base_branch()
  local branch = current_branch()
  return (branch and git("git config --get branch." .. branch .. ".base")) or "main"
end

local function diff_against(base)
  local mb = git("git merge-base HEAD " .. base)
  if not mb then
    vim.notify("No merge-base with " .. base, vim.log.levels.ERROR)
    return
  end
  require("gitsigns").change_base(mb, true)
  vim.notify("Gitsigns base: " .. base)
end

vim.keymap.set("n", "<leader>gm", function()
  diff_against(base_branch())
end, { desc = "Gitsigns: diff against this branch's base (default main)" })

vim.keymap.set("n", "<leader>gB", function()
  local branches = vim.fn.systemlist("git for-each-ref --format=%(refname:short) refs/heads")
  vim.ui.select(branches, { prompt = "Base branch for " .. current_branch() }, function(choice)
    if not choice then
      return
    end
    vim.fn.system({ "git", "config", "branch." .. current_branch() .. ".base", choice })
    diff_against(choice)
  end)
end, { desc = "Gitsigns: pick and remember base branch" })
