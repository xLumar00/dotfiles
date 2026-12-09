-- ====================================================================================================
-- explorer.lua
-- Snacks.nvim configuration: narrow Explorer sidebar (with Snacks.dim disabled).
-- ====================================================================================================

return {
  {
    "folke/snacks.nvim",
    opts = {
      dim = {
        enabled = false,
      },
      picker = {
        sources = {
          explorer = {
            layout = {
              layout = {
                width = 30,
                min_width = 30,
              },
            },
          },
        },
      },
    },
  },
}
