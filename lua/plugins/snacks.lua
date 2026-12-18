-- Some defaults adapted from LazyVim (https://github.com/LazyVim/LazyVim, Apache-2.0).

require("snacks").setup({
  picker = {
    layout = {
      preset = "vertical_fullscreen",
    },
    layouts = {
      vertical_fullscreen = {
        layout = {
          backdrop = false,
          box = "vertical",
          border = false,
          title = "{title} {live} {flags}",
          title_pos = "center",
          {
            win = "input",
            height = 1,
            border = "bottom",
          },
          {
            win = "list",
            border = "none",
          },
          {
            win = "preview",
            title = "{preview}",
            border = "top",
            height = 0.8,
          },
        },
      },
    },
  },
  words = { enabled = true }, -- highlight references to the word under the cursor
  scroll = { enabled = true }, -- smooth scrolling
  indent = { enabled = true }, -- indent guides
  scope = { enabled = true }, -- highlight the current block
})

local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { desc = desc })
end

-- Picker (a short set; add more when you miss one)
map("n", "<leader><space>", function()
  Snacks.picker.files()
end, "Find Files")
map("n", "<leader>ff", function()
  Snacks.picker.files()
end, "Find Files")
map("n", "<leader>fr", function()
  Snacks.picker.recent()
end, "Recent Files")
map("n", "<leader>,", function()
  Snacks.picker.buffers()
end, "Buffers")
map("n", "<leader>fb", function()
  Snacks.picker.buffers()
end, "Buffers")
map("n", "<leader>/", function()
  Snacks.picker.grep()
end, "Grep")
map("n", "<leader>sg", function()
  Snacks.picker.grep()
end, "Grep")
map("n", "<leader>-", function()
  Snacks.picker.grep()
end, "Grep")
map("n", "<leader>sb", function()
  Snacks.picker.lines()
end, "Buffer Lines")
map("n", "<leader>sM", function()
  Snacks.picker.man()
end, "Man Pages")
map("n", "<leader>su", function()
  Snacks.picker.undo()
end, "Undotree")
map("n", "<leader>sh", function()
  Snacks.picker.help()
end, "Help Pages")
map("n", "<leader>sk", function()
  Snacks.picker.keymaps()
end, "Keymaps")
map("n", "<leader>sd", function()
  Snacks.picker.diagnostics()
end, "Diagnostics")
map("n", "<leader>sD", function()
  Snacks.picker.diagnostics_buffer()
end, "Buffer Diagnostics")
map("n", "<leader>ss", function()
  Snacks.picker.lsp_symbols()
end, "LSP Symbols")
map("n", "<leader>sS", function()
  Snacks.picker.lsp_workspace_symbols()
end, "LSP Workspace Symbols")
map("n", "<leader>sR", function()
  Snacks.picker.resume()
end, "Resume Last Picker")

-- Git
map({ "n", "x" }, "<leader>gB", function()
  Snacks.gitbrowse()
end, "Git Browse (open)")
map({ "n", "x" }, "<leader>gY", function()
  Snacks.gitbrowse({
    open = function(url)
      vim.fn.setreg("+", url)
    end,
    notify = false,
  })
end, "Git Browse (copy)")
map("n", "<leader>gb", function()
  Snacks.picker.git_log_line()
end, "Git Blame Line")
-- Code review: what changed, browsed in the picker's diff preview.
-- <leader>gD (changes since the review base) is in config/keymaps.lua.
map("n", "<leader>gf", function()
  Snacks.picker.git_log_file()
end, "Git Current File History")
map("n", "<leader>gl", function()
  Snacks.picker.git_log({ cwd = Snacks.git.get_root() })
end, "Git Log")
map("n", "<leader>gL", function()
  Snacks.picker.git_log()
end, "Git Log (cwd)")
map("n", "<leader>gS", function()
  Snacks.picker.git_stash()
end, "Git Stash")
-- GitHub, through the gh CLI
map("n", "<leader>gi", function()
  Snacks.picker.gh_issue()
end, "GitHub Issues (open)")
map("n", "<leader>gI", function()
  Snacks.picker.gh_issue({ state = "all" })
end, "GitHub Issues (all)")
map("n", "<leader>gp", function()
  Snacks.picker.gh_pr()
end, "GitHub Pull Requests (open)")
map("n", "<leader>gP", function()
  Snacks.picker.gh_pr({ state = "all" })
end, "GitHub Pull Requests (all)")
map("n", "<leader>gs", function()
  Snacks.picker.git_status()
end, "Git Status")
map("n", "<leader>gd", function()
  Snacks.picker.git_diff()
end, "Git Diff (hunks)")

-- Buffers
map("n", "<leader>bd", function()
  Snacks.bufdelete()
end, "Delete Buffer")

-- UI toggles. <leader>uf (format) and <leader>ut (context) live with their plugins.
Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
Snacks.toggle.line_number():map("<leader>ul")
Snacks.toggle.diagnostics():map("<leader>ud")
Snacks.toggle.option("conceallevel", { off = 0, on = 2, name = "Conceal" }):map("<leader>uc")
Snacks.toggle.option("background", { off = "light", on = "dark", name = "Dark Background" }):map("<leader>ub")
Snacks.toggle.treesitter():map("<leader>uT")
Snacks.toggle.inlay_hints():map("<leader>uh")
Snacks.toggle.indent():map("<leader>ug")
