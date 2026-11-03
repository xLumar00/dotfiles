-- ====================================================================================================
-- copilot.lua
-- GitHub Copilot completion settings.
-- ====================================================================================================

return {
  {
    "zbirenbaum/copilot.lua",
    opts = {
      suggestion = {
        enabled = true,
        auto_trigger = true,
        keymap = {
          accept = "<M-l>",
          next = "<M-]>",
          prev = "<M-[>",
          dismiss = "<C-]>",
        },
      },
    },
  },
  {
    "CopilotC-Nvim/CopilotChat.nvim",
    lazy = false,
    opts = {
      -- Riadok 'model' tu úplne vynechajte
    },
  },
}
