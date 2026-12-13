-- nvim-treesitter (main branch) only installs parsers. Highlighting and
-- indentation are started below. Installing needs the tree-sitter CLI.
local parsers = {
  "bash",
  "diff",
  "dockerfile",
  "fish",
  "git_config",
  "gitcommit",
  "go",
  "gomod",
  "gosum",
  "graphql",
  "html",
  "java",
  "javascript",
  "jsdoc",
  "json",
  "lua",
  "luadoc",
  "markdown",
  "markdown_inline",
  "python",
  "query",
  "regex",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "xml",
  "yaml",
}

-- Runs in the background; already installed parsers are skipped.
require("nvim-treesitter").install(parsers)

vim.api.nvim_create_autocmd("FileType", {
  callback = function(event)
    local lang = vim.treesitter.language.get_lang(event.match)
    -- Filetypes without an installed parser keep Vim's regex highlighting.
    if not lang or not vim.treesitter.language.add(lang) then
      return
    end
    vim.treesitter.start(event.buf, lang)
    -- Without indent queries, keep the filetype's own indent script.
    if vim.treesitter.query.get(lang, "indents") then
      vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
