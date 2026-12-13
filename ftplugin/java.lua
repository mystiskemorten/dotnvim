-- Minimal Java: jdtls with the project root at the nearest pom.xml.
-- Only used to navigate code: no debugger, no test runner, no format on save
-- (see lua/plugins/conform.lua). Lombok is loaded for projects that use it.

-- Only real files. Library classes (jdt://) are attached by nvim-jdtls itself,
-- and buffers like gitsigns:// are not projects.
local file = vim.api.nvim_buf_get_name(0)
if vim.bo.buftype ~= "" or file:match("^%a[%w+.-]*://") then
  return
end

local root_dir = vim.fs.root(0, "pom.xml")
if not root_dir then
  vim.notify("jdtls not started: no pom.xml above this file", vim.log.levels.WARN)
  return
end

-- One jdtls workspace per project. The hash keeps two modules with the same
-- folder name (e.g. kompetanse in two repos) apart.
local project_id = vim.fn.fnamemodify(root_dir, ":t") .. "-" .. vim.fn.sha256(root_dir):sub(1, 8)
local cache_dir = vim.fn.stdpath("cache") .. "/jdtls/" .. project_id
local lombok_jar = vim.fn.expand("$MASON/share/jdtls/lombok.jar")

require("jdtls").start_or_attach({
  cmd = {
    "jdtls",
    "--jvm-arg=-javaagent:" .. lombok_jar,
    "-configuration",
    cache_dir .. "/config",
    "-data",
    cache_dir .. "/workspace",
  },
  root_dir = root_dir,
  capabilities = require("blink.cmp").get_lsp_capabilities(),
  settings = {
    java = {
      -- gd into a dependency shows its real source instead of decompiled code.
      maven = { downloadSources = true },
      -- Only used for navigation: no background builds. Compile errors show
      -- up after a save instead of while typing.
      autobuild = { enabled = false },
    },
  },
})
