-- Some defaults adapted from LazyVim (https://github.com/LazyVim/LazyVim, Apache-2.0).

-- LSP servers: the definitions come from nvim-lspconfig, the binaries from Mason.
-- Java is started separately by nvim-jdtls in ftplugin/java.lua.

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { spacing = 4, prefix = "●" },
  -- Same icons as the diagnostics in lualine.
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.HINT] = " ",
      [vim.diagnostic.severity.INFO] = " ",
    },
  },
  float = { border = "rounded" },
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      workspace = { checkThirdParty = false },
      completion = { callSnippet = "Replace" },
    },
  },
})

vim.lsp.config("graphql", {
  filetypes = { "graphql", "graphqls" },
})

-- Built locally from ~/projects/graphitron-lsp.
vim.lsp.config("graphitron", {
  cmd = { vim.fn.expand("~/projects/graphitron-lsp/target/release/graphitron-lsp") },
  filetypes = { "graphql", "graphqls" },
  root_markers = { ".git" },
})

vim.lsp.config("jsonls", {
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
})

vim.lsp.config("yamlls", {
  settings = {
    yaml = {
      -- SchemaStore.nvim provides the schemas instead of yamlls' own download.
      schemaStore = { enable = false, url = "" },
      schemas = require("schemastore").yaml.schemas(),
    },
  },
})

vim.lsp.config("tsc", {
  settings = {
    ["js/ts"] = {
      inlayHints = {
        enumMemberValues = { enabled = true },
        functionLikeReturnTypes = { enabled = false },
        parameterNames = { enabled = "literals", suppressWhenArgumentMatchesName = true },
        parameterTypes = { enabled = true },
        propertyDeclarationTypes = { enabled = true },
        variableTypes = { enabled = false },
      },
    },
  },
})

vim.lsp.enable({
  "bashls",
  "docker_compose_language_service",
  "dockerls",
  "fish_lsp",
  "gopls",
  "graphitron",
  "graphql",
  "jsonls",
  "lua_ls",
  "marksman",
  "pyright",
  "ruff",
  "taplo",
  "tsc",
  "yamlls",
})

vim.keymap.set("n", "<leader>cl", function()
  Snacks.picker.lsp_config()
end, { desc = "Lsp Info" })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local function map(mode, lhs, rhs, desc, opts)
      local options = vim.tbl_extend("force", { buffer = event.buf, desc = desc }, opts or {})
      vim.keymap.set(mode, lhs, rhs, options)
    end

    map("n", "gd", function()
      Snacks.picker.lsp_definitions()
    end, "Goto Definition")
    -- nowait: don't wait for Neovim's own grn/gra/grr/gri maps.
    map("n", "gr", function()
      Snacks.picker.lsp_references()
    end, "References", { nowait = true })
    map("n", "gI", function()
      Snacks.picker.lsp_implementations()
    end, "Goto Implementation")
    map("n", "gy", function()
      Snacks.picker.lsp_type_definitions()
    end, "Goto Type Definition")
    map("n", "gD", vim.lsp.buf.declaration, "Goto Declaration")
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action")
    map("n", "<leader>cr", vim.lsp.buf.rename, "Rename")
    map("n", "<leader>cA", function()
      vim.lsp.buf.code_action({ apply = true, context = { only = { "source" }, diagnostics = {} } })
    end, "Source Action")
    map("n", "gK", vim.lsp.buf.signature_help, "Signature Help")
    map("i", "<C-k>", vim.lsp.buf.signature_help, "Signature Help")

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then
      return
    end

    -- Inlay hints on by default. Toggle with <leader>uh.
    if client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
    end

    if client:supports_method("textDocument/codeLens") then
      map({ "n", "x" }, "<leader>cc", vim.lsp.codelens.run, "Run Codelens")
    end

    if client:supports_method("workspace/willRenameFiles") or client:supports_method("workspace/didRenameFiles") then
      map("n", "<leader>cR", function()
        Snacks.rename.rename_file()
      end, "Rename File")
    end

    -- Jump between highlighted references of the word under the cursor.
    -- Alt versions wrap around at the end of the file.
    if client:supports_method("textDocument/documentHighlight") then
      map("n", "]]", function()
        Snacks.words.jump(vim.v.count1)
      end, "Next Reference")
      map("n", "[[", function()
        Snacks.words.jump(-vim.v.count1)
      end, "Prev Reference")
      map("n", "<M-n>", function()
        Snacks.words.jump(vim.v.count1, true)
      end, "Next Reference")
      map("n", "<M-p>", function()
        Snacks.words.jump(-vim.v.count1, true)
      end, "Prev Reference")
    end
  end,
})
