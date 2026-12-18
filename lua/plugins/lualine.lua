-- Statusline laid out like LazyVim's, with your own separators, theme and
-- the location/progress you had at the right.

-- Path relative to the working directory, shortened to its last 3 parts.
-- [+] marks unsaved changes.
local function pretty_path()
  local path = vim.fn.expand("%:~:.")
  if path == "" then
    return ""
  end
  local parts = vim.split(path, "/", { plain = true })
  if #parts > 3 then
    path = "…/" .. table.concat(parts, "/", #parts - 2)
  end
  if vim.bo.modified then
    path = path .. " [+]"
  end
  return path
end

-- noice shows the command being typed and e.g. "recording @q" here, which
-- matters with cmdheight=0.
local function noice_status(kind)
  return {
    function()
      return require("noice").api.status[kind].get()
    end,
    cond = function()
      return require("noice").api.status[kind].has()
    end,
  }
end

-- Changed lines from gitsigns, so the counts follow the review base.
local function gitsigns_diff()
  local status = vim.b.gitsigns_status_dict
  if not status then
    return nil
  end
  return { added = status.added, modified = status.changed, removed = status.removed }
end

-- Number of plugins with an update; click it (or <leader>l) to review them.
local function plugin_updates()
  local pack_updates = require("pack_updates")
  return {
    function()
      return "󰚰 " .. pack_updates.count()
    end,
    cond = function()
      return pack_updates.count() > 0
    end,
    on_click = pack_updates.update,
    color = function()
      return { fg = Snacks.util.color("Special") }
    end,
  }
end

require("lualine").setup({
  options = {
    theme = require("lualine.themes.rose-pine-dawn"),
    globalstatus = true,
    component_separators = { left = "⎢", right = "⎥" },
    section_separators = { left = "", right = "" },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch" },
    lualine_c = {
      {
        "diagnostics",
        symbols = { error = " ", warn = " ", info = " ", hint = " " },
      },
      { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
      { pretty_path },
    },
    lualine_x = {
      noice_status("command"),
      noice_status("mode"),
      plugin_updates(),
      {
        "diff",
        symbols = { added = " ", modified = " ", removed = " " },
        source = gitsigns_diff,
      },
    },
    lualine_y = {
      { "location" },
    },
    lualine_z = {
      {
        "progress",
        fmt = function(str)
          return " " .. str
        end,
      },
    },
  },
})
