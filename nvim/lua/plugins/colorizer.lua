return {
  {
    "NvChad/nvim-colorizer.lua",
    enabled = true,
    opts = {
      filetypes = { "*" },
      user_default_options = {
        RGB = true,
        RRGGBB = true,
        names = false,
        rgb_fn = true, -- Toto je dôležité pre tvoje rgb(######)
        mode = "background", -- alebo "foreground"
        always_update = true, -- Aktualizuje farbu hneď pri písaní
      },
    },
  },
}
