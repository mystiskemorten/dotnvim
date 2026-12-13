local function augroup(name)
  return vim.api.nvim_create_augroup(name, { clear = true })
end

-- ── Carried over from LazyVim ──────────────────────────────────────────────

vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("highlight_yank"),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Reopen a file where you left it.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup("last_position"),
  callback = function(event)
    local buf = event.buf
    if vim.bo[buf].filetype == "gitcommit" or vim.b[buf].last_position_restored then
      return
    end
    vim.b[buf].last_position_restored = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local line_count = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= line_count then
      vim.api.nvim_win_set_cursor(0, mark)
    end
  end,
})

-- q closes help, quickfix and similar windows. Man pages have their own q.
-- :quit rather than :close, so q also works when it is the last window.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = { "help", "qf", "checkhealth", "gitsigns-blame" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>quit<cr>", { buffer = event.buf, silent = true, desc = "Close" })
  end,
})

-- Reload files changed outside Neovim.
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup("checktime"),
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd.checktime()
    end
  end,
})

-- Wrap and spell check in prose. Runs before your markdown autocmd below,
-- so NOTES.md still ends up without spell.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("wrap_spell"),
  pattern = { "text", "plaintex", "typst", "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- Filetypes from LazyVim's dotfiles extra, plus docker compose files so the
-- compose language server attaches.
vim.filetype.add({
  filename = {
    ["vifmrc"] = "vim",
    ["compose.yaml"] = "yaml.docker-compose",
    ["compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["docker-compose.yml"] = "yaml.docker-compose",
  },
  extension = { rasi = "rasi", rofi = "rasi", wofi = "rasi" },
  pattern = {
    [".*/waybar/config"] = "jsonc",
    [".*/mako/config"] = "dosini",
    [".*/kitty/.+%.conf"] = "kitty",
    ["%.env%.[%w_.-]+"] = "sh",
  },
})
vim.treesitter.language.register("bash", "kitty")
vim.treesitter.language.register("yaml", "yaml.docker-compose")

-- ── Your own ───────────────────────────────────────────────────────────────

vim.api.nvim_create_autocmd("FileType", {
  group = augroup("markdown_notes"),
  pattern = { "markdown" },
  callback = function(event)
    if vim.fs.basename(event.file) == "NOTES.md" then
      vim.diagnostic.enable(false, { bufnr = event.buf })
      vim.opt_local.spell = false
    else
      vim.opt_local.spelllang = "nb,en"
    end
  end,
})

-- Don't leave copies of gopass secrets on disk.
vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
  group = augroup("gopass"),
  pattern = "/dev/shm/gopass*",
  callback = function()
    vim.opt_local.swapfile = false
    vim.opt_local.backup = false
    vim.opt_local.undofile = false
    vim.opt_local.shada = ""
  end,
})
