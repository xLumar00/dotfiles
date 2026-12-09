-- ====================================================================================================
-- minimap.lua
-- Minimap support via mini.map (similar to VS Code minimap on the right side).
-- ====================================================================================================

return {
  {
    "nvim-mini/mini.map",
    version = false,
    event = "LazyFile",
    keys = {
      {
        "<leader>um",
        function()
          local map = require("mini.map")
          local cur_win = map.current.win_data[vim.api.nvim_get_current_tabpage()]
          local is_open = cur_win ~= nil and vim.api.nvim_win_is_valid(cur_win)
          if is_open then
            map.close()
            vim.g._minimap_user_closed = true
          else
            map.open()
            vim.g._minimap_user_closed = false
          end
        end,
        desc = "Toggle Minimap",
      },
      {
        "<leader>uM",
        function()
          require("mini.map").toggle_focus()
        end,
        desc = "Focus Minimap",
      },
    },
    opts = function()
      local map = require("mini.map")
      return {
        integrations = {
          map.gen_integration.builtin_search(),
          map.gen_integration.diagnostic(),
          map.gen_integration.gitsigns(),
        },
        symbols = {
          encode = map.gen_encode_symbols.dot("4x2"),
          scroll_line = "·",
          scroll_view = "┃",
        },
        window = {
          side = "right",
          width = 12,
          winblend = 15,
          show_integration_count = false,
        },
      }
    end,
    config = function(_, opts)
      local map = require("mini.map")
      map.setup(opts)

      local function has_copilot_chat()
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
          if vim.api.nvim_win_is_valid(win) then
            local buf = vim.api.nvim_win_get_buf(win)
            if vim.bo[buf].filetype == "copilot-chat" then
              return true
            end
          end
        end
        return false
      end

      local augroup = vim.api.nvim_create_augroup("minimap_auto_open", { clear = true })

      -- Auto-open for standard files when not closed by user and Copilot is not open
      if vim.g.minimap_auto_start ~= false then
        vim.api.nvim_create_autocmd("BufEnter", {
          group = augroup,
          callback = function(args)
            if vim.g._minimap_user_closed or has_copilot_chat() then
              return
            end
            if vim.bo[args.buf].buftype == "" and vim.bo[args.buf].filetype ~= "" then
              vim.schedule(function()
                if not vim.g._minimap_user_closed and not has_copilot_chat() and vim.api.nvim_buf_is_valid(args.buf) and vim.bo[args.buf].buftype == "" then
                  local cur_win = map.current.win_data[vim.api.nvim_get_current_tabpage()]
                  if not (cur_win and vim.api.nvim_win_is_valid(cur_win)) then
                    map.open()
                  end
                end
              end)
            end
          end,
        })
      end

      -- Hide minimap when CopilotChat opens so it never obstructs chat text
      vim.api.nvim_create_autocmd("FileType", {
        group = augroup,
        pattern = "copilot-chat",
        callback = function()
          map.close()
        end,
      })

      -- Restore minimap when CopilotChat closes
      vim.api.nvim_create_autocmd({ "BufWipeout", "BufHidden", "WinClosed" }, {
        group = augroup,
        callback = function()
          vim.schedule(function()
            if not has_copilot_chat() and not vim.g._minimap_user_closed and vim.g.minimap_auto_start ~= false then
              local cur_buf = vim.api.nvim_get_current_buf()
              if vim.bo[cur_buf].buftype == "" and vim.bo[cur_buf].filetype ~= "" and vim.bo[cur_buf].filetype ~= "copilot-chat" then
                local cur_win = map.current.win_data[vim.api.nvim_get_current_tabpage()]
                if not (cur_win and vim.api.nvim_win_is_valid(cur_win)) then
                  map.open()
                end
              end
            end
          end)
        end,
      })
    end,
  },
}
