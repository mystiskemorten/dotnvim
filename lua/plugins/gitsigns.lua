-- Some defaults adapted from LazyVim (https://github.com/LazyVim/LazyVim, Apache-2.0).

-- Git signs and hunk keymaps. The review keymaps
-- (<leader>gD, <leader>gm, <leader>gM, <leader>gr) live in config/keymaps.lua.

local gitsigns = require("gitsigns")

local function on_attach(buffer)
  local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = buffer, desc = desc, silent = true })
  end

  -- In a diff window, ]h/[h fall back to Vim's own ]c/[c.
  map("n", "]h", function()
    if vim.wo.diff then
      vim.cmd.normal({ "]c", bang = true })
    else
      gitsigns.nav_hunk("next")
    end
  end, "Next Hunk")
  map("n", "[h", function()
    if vim.wo.diff then
      vim.cmd.normal({ "[c", bang = true })
    else
      gitsigns.nav_hunk("prev")
    end
  end, "Prev Hunk")
  map("n", "]H", function()
    gitsigns.nav_hunk("last")
  end, "Last Hunk")
  map("n", "[H", function()
    gitsigns.nav_hunk("first")
  end, "First Hunk")

  map({ "n", "x" }, "<leader>ghs", ":Gitsigns stage_hunk<CR>", "Stage Hunk")
  map({ "n", "x" }, "<leader>ghr", ":Gitsigns reset_hunk<CR>", "Reset Hunk")
  map("n", "<leader>ghS", gitsigns.stage_buffer, "Stage Buffer")
  map("n", "<leader>ghR", gitsigns.reset_buffer, "Reset Buffer")
  map("n", "<leader>ghp", gitsigns.preview_hunk_inline, "Preview Hunk Inline")
  map("n", "<leader>ghb", function()
    gitsigns.blame_line({ full = true })
  end, "Blame Line")
  map("n", "<leader>ghB", gitsigns.blame, "Blame Buffer")
  map("n", "<leader>ghd", function()
    require("review").diff_file()
  end, "Diff Against Review Base")
  map("n", "<leader>ghD", function()
    gitsigns.diffthis("~")
  end, "Diff This ~")
  map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Select Hunk")
end

local bar = { text = "▎" }
local triangle = { text = "" }

gitsigns.setup({
  signs = {
    add = bar,
    change = bar,
    delete = triangle,
    topdelete = triangle,
    changedelete = bar,
    untracked = bar,
  },
  signs_staged = {
    add = bar,
    change = bar,
    delete = triangle,
    topdelete = triangle,
    changedelete = bar,
  },
  on_attach = on_attach,
})

Snacks.toggle
  .new({
    name = "Git Signs",
    get = function()
      return require("gitsigns.config").config.signcolumn
    end,
    set = function(enabled)
      gitsigns.toggle_signs(enabled)
    end,
  })
  :map("<leader>uG")
