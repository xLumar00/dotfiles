return {
  -- 1. Mason - automatic installation of the Lemminx LSP
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = { "lemminx" },
    },
  },

  -- 2. LSP configuration for lemminx
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lemminx = {
          filetypes = { "xml", "xaml", "axaml" },
        },
      },
    },
  },
}
