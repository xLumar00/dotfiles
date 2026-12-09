-- ====================================================================================================
-- colorizer.lua
-- Inline color previews for RGB, hex, and rgb() values.
-- ====================================================================================================

return {
  {
    "NvChad/nvim-colorizer.lua",
    event = "LazyFile",
    opts = {
      filetypes = { "*" },
      user_default_options = {
        RGB = true,
        RRGGBB = true,
        names = false,
        rgb_fn = true, -- Required for rgb(...) values.
        mode = "background", -- Or "foreground".
        always_update = true, -- Update the preview while typing.
      },
    },
  },
}

-- ====================================================================================================
