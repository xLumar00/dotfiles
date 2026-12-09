-- ====================================================================================================
-- transparent.lua
-- Transparent background groups for Neovim.
-- ====================================================================================================

return {
  "xiyaowong/transparent.nvim",
  lazy = false,
  opts = {
    extra_groups = {
      "NormalNC", -- Inactive split windows (non-current).
      "NormalFloat", -- Floating windows (hover, diagnostics, minimap, which-key, etc.).
      "FloatBorder", -- Floating window borders.
      "FloatTitle", -- Floating window titles.
      "WinBar", -- Window top bar.
      "WinBarNC", -- Inactive window top bar.
      "FoldColumn", -- Fold gutter column.
      "VertSplit", -- Legacy split separator.
      "WinSeparator", -- Split separator.
      "StatusLineTerm", -- Terminal statusline.
      "StatusLineTermNC", -- Inactive terminal statusline.
      "Terminal", -- Built-in terminal windows.
      "TabLine", -- Tabline background.
      "TabLineFill", -- Tabline empty space.
      "TabLineSel", -- Active tabline item.
      "Pmenu", -- Completion popup menu.
      "PmenuBorder", -- Completion popup border.
      "PmenuSbar", -- Completion popup scrollbar gutter.
      "SnacksNormal", -- Snacks file manager sidebar.
      "MiniMapNormal", -- Minimap floating window.
      "AerialNormal", -- Aerial outline sidebar.
      "AerialNormalNC", -- Inactive Aerial outline sidebar.
      "TroubleNormal", -- Trouble diagnostics window.
      "TroubleNormalNC", -- Inactive Trouble window.
      "WhichKeyNormal", -- Which-key popup window.
      "LazyNormal", -- Lazy.nvim UI window.
      "MasonNormal", -- Mason UI window.
      "TreesitterContext", -- Sticky treesitter context window.
      "TreesitterContextLineNumber", -- Sticky context line numbers.
      "TreesitterContextSeparator", -- Sticky context separator.
      "NoiceCmdlinePopup", -- Noice command-line popup.
      "NoicePopup", -- Noice general popup.
      "NoiceConfirm", -- Noice confirmation popup.
      "BlinkCmpMenu", -- Blink completion menu.
      "BlinkCmpMenuBorder", -- Blink completion menu border.
      "BlinkCmpDoc", -- Blink documentation float.
      "BlinkCmpDocBorder", -- Blink documentation border.
      "BlinkCmpSignatureHelp", -- Blink signature help float.
      "BlinkCmpSignatureHelpBorder", -- Blink signature help border.
    },
  },
  config = function(_, opts)
    require("transparent").setup(opts)
    require("transparent").clear_prefix("Snacks")
    vim.cmd("TransparentEnable")
  end,
}


-- ====================================================================================================
