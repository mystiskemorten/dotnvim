-- Mason installs the tools below into this config's own data folder.
require("mason").setup()

vim.keymap.set("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason" })

local tools = {
  -- LSP servers
  "bash-language-server",
  "docker-compose-language-service",
  "dockerfile-language-server",
  "fish-lsp",
  -- Pinned: newer gopls needs Go 1.27, this machine has 1.26.
  { "gopls", version = "v0.23.0" },
  "graphql-language-service-cli",
  -- Pinned: the registry's current jdtls snapshot link is dead (404).
  { "jdtls", version = "v1.63.0" },
  "json-lsp",
  "lua-language-server",
  "marksman",
  "pyright",
  "ruff",
  "taplo",
  "tsc",
  "yaml-language-server",
  -- Formatters
  "gofumpt",
  "goimports",
  "markdown-toc",
  "prettier",
  "shfmt",
  "stylua",
  -- Linters
  "golangci-lint",
  "hadolint",
  "markdownlint-cli2",
  "shellcheck",
}

local registry = require("mason-registry")

-- A tool is a name, or { name, version = "..." } to pin it.
local function install_missing(tool)
  local name = type(tool) == "table" and tool[1] or tool
  local version = type(tool) == "table" and tool.version or nil
  local package = registry.get_package(name)
  if package:is_installed() or package:is_installing() then
    return
  end
  vim.notify("Mason: installing " .. name)
  package:install({ version = version }, function(success, err)
    -- Mason calls back outside the main loop, where vim.notify isn't allowed.
    vim.schedule(function()
      if success then
        vim.notify("Mason: installed " .. name)
      else
        vim.notify("Mason: failed to install " .. name .. ": " .. tostring(err), vim.log.levels.ERROR)
      end
    end)
  end)
end

registry.refresh(function(success)
  if not success then
    vim.notify("Mason: could not refresh the registry, skipped installing missing tools", vim.log.levels.ERROR)
    return
  end
  for _, tool in ipairs(tools) do
    install_missing(tool)
  end
end)
