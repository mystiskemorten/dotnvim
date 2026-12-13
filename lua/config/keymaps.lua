local map = vim.keymap.set

-- ── Carried over from LazyVim ──────────────────────────────────────────────

map("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window" })
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })

map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })
map({ "i", "n", "s" }, "<Esc>", "<cmd>noh<cr><esc>", { desc = "Escape and Clear hlsearch" })

local function jump_diagnostic(count, severity)
  return function()
    vim.diagnostic.jump({ count = count, severity = severity, float = true })
  end
end
map("n", "]d", jump_diagnostic(1), { desc = "Next Diagnostic" })
map("n", "[d", jump_diagnostic(-1), { desc = "Prev Diagnostic" })
map("n", "]e", jump_diagnostic(1, vim.diagnostic.severity.ERROR), { desc = "Next Error" })
map("n", "[e", jump_diagnostic(-1, vim.diagnostic.severity.ERROR), { desc = "Prev Error" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })

-- [q and ]q for the quickfix list are Neovim defaults.
local function quickfix_is_open()
  return vim.fn.getqflist({ winid = 0 }).winid ~= 0
end

map("n", "<leader>xq", function()
  if quickfix_is_open() then
    vim.cmd.cclose()
  else
    vim.cmd.copen()
  end
end, { desc = "Toggle Quickfix List" })

-- Replaces harpoon: <leader>1-9 jump to that quickfix entry while the list is open.
for entry = 1, 9 do
  map("n", "<leader>" .. entry, function()
    if not quickfix_is_open() then
      return -- only active while the quickfix window is open
    end
    local size = vim.fn.getqflist({ size = 0 }).size
    if entry > size then
      vim.notify("Quickfix has only " .. size .. " entries", vim.log.levels.WARN)
      return
    end
    vim.cmd.cc(entry)
  end, { desc = "Quickfix Entry " .. entry })
end

map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit All" })
map("n", "<leader>l", function()
  vim.pack.update()
end, { desc = "Update Plugins" })

-- Replaces flash.nvim's s.
map({ "n", "x", "o" }, "s", function()
  require("jump").jump()
end, { desc = "Jump" })

-- ── Your own ───────────────────────────────────────────────────────────────

-- Trim space
map("n", "J", "mzJ`z")

-- Next and prev search result
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Yank from position to end of line
map("n", "Y", "yg$")

-- greatest remap ever
map("x", "<leader>p", [["_dP]])

-- next greatest remap ever : asbjornHaland
map({ "n", "v" }, "<leader>y", [["+y]])
map("n", "<leader>Y", [["+Y]])

map({ "n", "v" }, "<leader>d", [["_d]])

-- chmod
map("n", "<leader>fx", "<cmd>!chmod +x %<CR>", { silent = true })

-- Replace text
map("n", "<leader>rw", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gc<Left><Left><Left>]], { desc = "Replace word" })
map("v", "<leader>rc", [["hy:%s/<C-r>h//gc<Left><Left><Left>]], { desc = "Replace text and confirm" })
map("v", "<leader>ri", [["hy:%s/<C-r>h//gI<Left><Left><Left>]], { desc = "Replace text not confirm" })
map("n", "<leader>rq", [[:cdo s/foo/bar/gI]], { desc = "Replace text in quicklist" })

-- change keymaps due to norwegian keyboard layout
map("n", "<leader>|", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
map("n", "<leader>+", "<C-W>s", { desc = "Split window below", remap = true })
map("n", "<leader>å", "<C-W>v", { desc = "Split window right", remap = true })

-- Copy "path:line" of the cursor to the clipboard
map("n", "<leader>fy", function()
  local filepath = vim.fn.fnamemodify(vim.fn.expand("%"), ":~:.")
  local lineno = vim.api.nvim_win_get_cursor(0)[1]
  local reference = filepath .. ":" .. lineno
  vim.fn.setreg("+", reference)
  print(reference)
end, { silent = true, desc = "Copy file:line" })

-- tmux
map("n", "<C-f>", "<cmd>silent !tmux neww tmux-sessionizer<CR>")
map("n", "<M-1>", "<cmd>silent !tmux neww tmux-session-jump 1<CR>")
map("n", "<M-2>", "<cmd>silent !tmux neww tmux-session-jump 2<CR>")
map("n", "<M-3>", "<cmd>silent !tmux neww tmux-session-jump 3<CR>")
map("n", "<M-4>", "<cmd>silent !tmux neww tmux-session-jump 4<CR>")

-- Gitsigns: diff against the branch this branch was made from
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

map("n", "<leader>gm", function()
  diff_against(base_branch())
end, { desc = "Gitsigns: diff against this branch's base (default main)" })

map("n", "<leader>gM", function()
  local branches = vim.fn.systemlist("git for-each-ref --format=%(refname:short) refs/heads")
  vim.ui.select(branches, { prompt = "Base branch for " .. current_branch() }, function(choice)
    if not choice then
      return
    end
    vim.fn.system({ "git", "config", "branch." .. current_branch() .. ".base", choice })
    diff_against(choice)
  end)
end, { desc = "Gitsigns: pick and remember base branch" })
