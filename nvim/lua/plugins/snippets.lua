-- ====================================================================================================
-- snippets.lua
-- LuaSnip configuration and custom C snippets.
-- ====================================================================================================

return {
  {
    "L3MON4D3/LuaSnip",
    config = function(plugin, opts)
      local ls = require("luasnip")
      ls.setup(opts)


      -- ====================================================================================================
      -- C header snippet
      -- ====================================================================================================

      ls.add_snippets("c", {
        ls.snippet("vuthdr", {
          ls.text_node({ "/**", " * Projekt: " }),
          ls.insert_node(1, "IFJ26"),
          ls.text_node({ "", " * Subor:   " }),
          ls.function_node(function()
            return vim.fn.expand("%:t") -- Insert the current file name (for example, error.c).
          end),
          ls.text_node({
            "",
            " * Autor:   Marek Luptak xluptam00",
            " */",
            "",
            "",
          }),
          ls.insert_node(0),
        }),
      })
    end,
  },


  -- ====================================================================================================
  -- Completion integration
  -- ====================================================================================================

  {
    "saghen/blink.cmp",
    opts = {
      snippets = {
        preset = "luasnip",
      },
    },
  },
}


-- ====================================================================================================
