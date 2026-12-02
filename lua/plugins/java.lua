return {
  {
    "mfussenegger/nvim-jdtls",
    opts = {
      dap_main = false,
      root_dir = function(path)
        return vim.fs.root(path, "pom.xml")
      end,
    },
  },
}
