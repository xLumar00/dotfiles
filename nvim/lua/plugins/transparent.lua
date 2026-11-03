-- ====================================================================================================
-- transparent.lua
-- Transparent background groups for Neovim.
-- ====================================================================================================

return {
  "xiyaowong/transparent.nvim",
  lazy = false,
  config = function(_, opts)
    require("transparent").setup({
      extra_groups = {
        "NormalNC", -- Inactive split windows (non-current).
        "SnacksNormal", -- Snacks file manager sidebar.
      },
    })
    require("transparent").clear_prefix("Snacks")
    vim.cmd("TransparentEnable")
  end,
}


-- ====================================================================================================
