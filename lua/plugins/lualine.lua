require("lualine").setup({
  options = {
    theme = require("lualine.themes.rose-pine-dawn"),
    globalstatus = true,
    component_separators = { left = "⎢", right = "⎥" },
    section_separators = { left = "", right = "" },
  },
  sections = {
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
