-- Neovim's built-in directory browser (:h dir). Read-only: <CR> opens, a/o
-- open in a split, - goes up, R reloads, 1- opens the working directory.

-- The file the listing was opened from, per window, so q can go back to it
-- even after moving through several directories.
local function remember_return_buffer()
  if vim.bo.filetype ~= "directory" then
    vim.w.dir_return_buf = vim.api.nvim_get_current_buf()
  end
end

-- Opened from an empty, unnamed buffer (plain `nvim`), the listing reuses
-- that buffer, so there is nothing to switch back to: open a new empty one.
-- Opened without any buffer to return to (`nvim .`), close the listing with
-- :quit, like q in help and quickfix (config/autocmds.lua).
local function return_to_file()
  local buf = vim.w.dir_return_buf
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    vim.cmd.quit()
    return
  end
  if vim.bo[buf].filetype == "directory" then
    vim.cmd.enew()
    return
  end
  vim.api.nvim_win_set_buf(0, buf)
end

-- From a file: open its folder with the cursor on it. In a listing: go up.
vim.keymap.set("n", { "-", "<leader>e" }, function()
  remember_return_buffer()
  return "<Plug>(nvim-dir-up)"
end, { expr = true, remap = true, desc = "Explorer" })

local group = vim.api.nvim_create_augroup("dir_browser", { clear = true })

-- Icons from mini.icons before each entry, and folder names coloured like
-- folders. (Inline virtual text from a decoration provider is not drawn, so
-- the marks are set once per render instead.)
local icons_namespace = vim.api.nvim_create_namespace("dir_icons")

local function decorate(buf)
  vim.api.nvim_buf_clear_namespace(buf, icons_namespace, 0, -1)
  for row, name in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, true)) do
    local is_directory = name:sub(-1) == "/"
    local category = is_directory and "directory" or "file"
    local icon, icon_hl = MiniIcons.get(category, (name:gsub("/$", "")))
    vim.api.nvim_buf_set_extmark(buf, icons_namespace, row - 1, 0, {
      virt_text = { { icon .. " ", icon_hl } },
      virt_text_pos = "inline",
      end_col = is_directory and #name or nil,
      hl_group = is_directory and "Directory" or nil,
    })
  end
end

-- dir lists the buffer and redraws the entries on every render (also on R),
-- so unlist it again and redraw the icons after each one.
vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "DirReadPost",
  callback = function(event)
    vim.bo[event.buf].buflisted = false -- keep listings out of the buffer picker
    decorate(event.buf)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "directory",
  callback = function(event)
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = event.buf, remap = true, desc = desc })
    end
    map("q", return_to_file, "Back to File or Close")
    map("<leader>e", return_to_file, "Back to File or Close")
    map("+", "<Plug>(nvim-dir-up)", "Parent Directory") -- next to - on a Norwegian keyboard
    map("?", "1<Plug>(nvim-dir-up)", "Working Directory")
  end,
})
