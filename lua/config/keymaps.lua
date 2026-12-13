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

-- Keep the selection after indenting, so >>> indents three steps.
map("x", "<", "<gv", { desc = "Indent Left" })
map("x", ">", ">gv", { desc = "Indent Right" })

map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })
map({ "i", "n", "s" }, "<Esc>", "<cmd>noh<cr><esc>", { desc = "Escape and Clear hlsearch" })

local function open_diagnostic_float(_, bufnr)
  vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
end

local function jump_diagnostic(count, severity)
  return function()
    vim.diagnostic.jump({ count = count, severity = severity, on_jump = open_diagnostic_float })
  end
end
map("n", "]d", jump_diagnostic(1), { desc = "Next Diagnostic" })
map("n", "[d", jump_diagnostic(-1), { desc = "Prev Diagnostic" })
map("n", "]e", jump_diagnostic(1, vim.diagnostic.severity.ERROR), { desc = "Next Error" })
map("n", "[e", jump_diagnostic(-1, vim.diagnostic.severity.ERROR), { desc = "Prev Error" })
map("n", "]w", jump_diagnostic(1, vim.diagnostic.severity.WARN), { desc = "Next Warning" })
map("n", "[w", jump_diagnostic(-1, vim.diagnostic.severity.WARN), { desc = "Prev Warning" })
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

-- Incremental selection with Neovim's built-in treesitter node objects:
-- <C-Space> selects the node under the cursor and grows to its parent on
-- every press, <BS> shrinks back to the child. (an/in are Neovim defaults,
-- hence remap.)
map("n", "<C-Space>", "van", { remap = true, desc = "Treesitter Incremental Selection" })
map({ "x", "o" }, "<C-Space>", "an", { remap = true, desc = "Treesitter Incremental Selection" })
map("x", "<BS>", "in", { remap = true, desc = "Treesitter Shrink Selection" })

-- Replaces flash.nvim's s.
map({ "n", "x", "o" }, "s", function()
  require("jump").jump()
end, { desc = "Jump" })

-- ── Your own ───────────────────────────────────────────────────────────────

-- Trim space
map("n", "J", "mzJ`z")

-- Half-page scroll that ends with the cursor centered. Both steps run in one
-- function, so smooth scrolling sees a single view change and animates it
-- once. (As a key mapping like "<C-d>zz", snacks starts animating after the
-- first key and the second one scrolls from the wrong place.)
local function scroll_centered(keys)
  return function()
    vim.cmd("normal! " .. vim.keycode(keys) .. "zz")
  end
end
map("n", "<C-d>", scroll_centered("<C-d>"), { desc = "Half Page Down (centered)" })
map("n", "<C-u>", scroll_centered("<C-u>"), { desc = "Half Page Up (centered)" })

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

-- Code review against the branch this one was made from (see lua/review.lua)
local review = require("review")
map("n", "<leader>gD", review.start, { desc = "Review: changes since base (also sets gitsigns)" })
map("n", "<leader>gm", review.apply_signs, { desc = "Review: gitsigns against base" })
map("n", "<leader>gM", review.pick_base, { desc = "Review: pick and remember base branch" })
map("n", "<leader>gr", review.stop, { desc = "Review: gitsigns back to index" })
