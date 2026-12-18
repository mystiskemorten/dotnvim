-- Some defaults adapted from LazyVim (https://github.com/LazyVim/LazyVim, Apache-2.0).

local conform = require("conform")

-- Only use prettier in projects that have a prettier config.
local function has_prettier_config(_, ctx)
  local cached = vim.b[ctx.buf].has_prettier_config
  if cached ~= nil then
    return cached
  end
  -- Exit code 0: config found. 1: no config. Anything else is a real error.
  local result = vim.system({ "prettier", "--find-config-path", ctx.filename }):wait()
  if result.code > 1 then
    vim.notify("prettier --find-config-path failed: " .. result.stderr, vim.log.levels.ERROR)
    return false
  end
  local found = result.code == 0
  vim.b[ctx.buf].has_prettier_config = found
  return found
end

-- markdownlint-cli2 --fix only when markdownlint has something to say.
local function has_markdownlint_diagnostics(_, ctx)
  local diagnostics = vim.diagnostic.get(ctx.buf)
  for _, diagnostic in ipairs(diagnostics) do
    if diagnostic.source == "markdownlint" then
      return true
    end
  end
  return false
end

-- markdown-toc only when the file has a <!-- toc --> marker.
local function has_toc_marker(_, ctx)
  local lines = vim.api.nvim_buf_get_lines(ctx.buf, 0, -1, false)
  for _, line in ipairs(lines) do
    if line:find("<!%-%- toc %-%->") then
      return true
    end
  end
  return false
end

local prettier_filetypes = {
  "css",
  "graphql",
  "html",
  "javascript",
  "javascriptreact",
  "json",
  "jsonc",
  "scss",
  "typescript",
  "typescriptreact",
  "yaml",
}

local formatters_by_ft = {
  fish = { "fish_indent" },
  go = { "goimports", "gofumpt" },
  lua = { "stylua" },
  markdown = { "prettier", "markdownlint-cli2", "markdown-toc" },
  sh = { "shfmt" },
}
for _, filetype in ipairs(prettier_filetypes) do
  formatters_by_ft[filetype] = { "prettier" }
end

conform.setup({
  formatters_by_ft = formatters_by_ft,
  formatters = {
    prettier = { condition = has_prettier_config },
    ["markdownlint-cli2"] = { condition = has_markdownlint_diagnostics },
    ["markdown-toc"] = { condition = has_toc_marker },
  },
  -- Java, Python, TOML and others without a formatter above use their LSP server.
  default_format_opts = { lsp_format = "fallback" },
  format_on_save = function(buf)
    if vim.g.autoformat == false then
      return nil
    end
    -- Java is only read, and jdtls' Eclipse style differs from the team's code.
    -- <leader>cf still formats by hand.
    if vim.bo[buf].filetype == "java" then
      return nil
    end
    return { timeout_ms = 3000, lsp_format = "fallback" }
  end,
})

vim.keymap.set({ "n", "x" }, "<leader>cf", function()
  conform.format()
end, { desc = "Format" })

-- Formats code embedded in another language, e.g. SQL or GraphQL in strings.
vim.keymap.set({ "n", "x" }, "<leader>cF", function()
  conform.format({ formatters = { "injected" }, timeout_ms = 3000 })
end, { desc = "Format Injected Langs" })

Snacks.toggle
  .new({
    name = "Auto Format",
    get = function()
      return vim.g.autoformat ~= false
    end,
    set = function(enabled)
      vim.g.autoformat = enabled
    end,
  })
  :map("<leader>uf")
