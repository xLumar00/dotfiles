-- ====================================================================================================
-- options.lua
-- User Neovim options loaded before lazy.nvim starts.
-- ====================================================================================================

-- Lines are numbered from start of a file and not from the cursor position.
vim.opt.relativenumber = false

-- Disable Copilot popup completion source (use inline ghost text instead).
vim.g.ai_cmp = false

-- Minimap (mini.map) enabled and opened by default for file buffers.
vim.g.minimap_auto_start = true

-- Map XAML and Avalonia XAML (.axaml) extensions to XML.
vim.filetype.add({
  extension = {
    xaml = "xml",
    axaml = "xml",
  },
})
-- ====================================================================================================
