require("rose-pine").setup({
  styles = {
    transparency = true,
  },
  palette = {
    dawn = {
      text = "#464261",
    },
  },
})

-- background=light picks the dawn variant.
vim.cmd.colorscheme("rose-pine")
