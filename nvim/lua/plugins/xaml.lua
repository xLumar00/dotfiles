return {
  -- 1. Assign the .xaml extension to the XML filetype
  {
    "LazyVim/LazyVim",
    opts = function()
      vim.filetype.add({
        extension = {
          xaml = "xml",
        },
      })
    end,
  },

  -- 2. Treesitter syntax highlighting for XML / XAML
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      if type(opts.ensure_installed) == "table" then
        table.insert(opts.ensure_installed, "xml")
      end
    end,
  },

  -- 3. Mason - automatic installation of the Lemminx LSP
  {
    "williamboman/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      table.insert(opts.ensure_installed, "lemminx")
    end,
  },

  -- 4. LSP configuration for lemminx
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lemminx = {
          filetypes = { "xml", "xaml" },
        },
      },
    },
  },
}
