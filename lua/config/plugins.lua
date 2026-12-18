-- All plugins, installed by vim.pack. Versions are pinned in nvim-pack-lock.json.
-- Update with <leader>l (vim.pack.update), review, then :write to apply.

local function github(repo)
  return "https://github.com/" .. repo
end

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(event)
    if event.data.kind ~= "update" then
      return
    end
    require("pack_updates").mark_updated(event.data.spec.name)
    -- After nvim-treesitter updates, its parsers must be updated too.
    if event.data.spec.name == "nvim-treesitter" then
      vim.cmd("TSUpdate")
    end
  end,
})

-- Look for plugin updates once Neovim has started; the count shows in lualine.
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    require("pack_updates").check()
  end,
})

vim.pack.add({
  -- Looks
  { src = github("rose-pine/neovim"), name = "rose-pine" },
  github("nvim-mini/mini.icons"),
  github("nvim-lualine/lualine.nvim"),
  github("MunifTanjim/nui.nvim"),
  github("folke/noice.nvim"),
  github("folke/which-key.nvim"),

  -- Editing and navigation
  github("folke/snacks.nvim"),
  github("stevearc/oil.nvim"),
  github("lewis6991/gitsigns.nvim"),
  { src = github("saghen/blink.cmp"), version = vim.version.range("1.*") },
  github("rafamadriz/friendly-snippets"),

  -- Languages
  github("nvim-treesitter/nvim-treesitter"),
  github("nvim-treesitter/nvim-treesitter-context"),
  github("neovim/nvim-lspconfig"),
  github("mason-org/mason.nvim"),
  github("folke/lazydev.nvim"),
  github("b0o/SchemaStore.nvim"),
  github("stevearc/conform.nvim"),
  github("mfussenegger/nvim-lint"),
  github("mfussenegger/nvim-jdtls"),

  -- Claude
  { src = github("ThorstenRhau/brygga.nvim"), version = vim.version.range("*") },
}, { confirm = false })

-- Order matters: icons and snacks first, since others use them.
require("plugins.colorscheme")
require("plugins.icons")
require("plugins.snacks")
require("plugins.lualine")
require("plugins.noice")
require("plugins.which-key")
require("plugins.oil")
require("plugins.gitsigns")
require("plugins.blink")
require("plugins.treesitter")
require("plugins.treesitter-context")
require("plugins.lazydev")
require("plugins.mason")
require("plugins.conform")
require("plugins.lint")
require("plugins.claude")
