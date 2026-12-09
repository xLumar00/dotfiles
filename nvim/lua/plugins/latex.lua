-- ====================================================================================================
-- latex.lua
-- VimTeX, TexLab LSP, tex-fmt formatting, live Zathura PDF preview, and Snacks inline math/PDF.
-- ====================================================================================================

--- Register TeX-friendly autopairs on a buffer once mini.pairs is loaded.
---@param bufnr integer
local function setup_tex_pairs(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end
  local ft = vim.bo[bufnr].filetype
  if ft ~= "tex" and ft ~= "plaintex" then
    return
  end

  -- Avoid pairing single quotes in LaTeX text (apostrophes and '' closing quotes).
  vim.keymap.set("i", "'", "'", { buffer = bufnr, desc = "Literal apostrophe in LaTeX" })

  if _G.MiniPairs then
    MiniPairs.map_buf(bufnr, "i", "$", {
      action = "closeopen",
      pair = "$$",
      neigh_pattern = "[^\\].",
      register = { cr = false },
    })
  end
end

--- Apply crisp Alduin/Kitty foreground color to Snacks inline math equations.
local function set_snacks_math_hl()
  vim.api.nvim_set_hl(0, "SnacksImageMath", { fg = "#DFDFAF" })
end

return {
  -- 1. VimTeX: continuous latexmk compilation, Wayland Zathura live reload, SyncTeX, imaps & conceal
  {
    "lervag/vimtex",
    init = function()
      vim.g.tex_flavor = "latex"

      -- Wayland/Hyprland-safe Zathura backend (no xdotool dependency; uses D-Bus + SyncTeX).
      vim.g.vimtex_view_method = "zathura_simple"
      vim.g.vimtex_view_automatic = 1
      vim.g.vimtex_view_forward_search_on_start = 1

      -- Continuous background compilation via latexmk with SyncTeX enabled.
      vim.g.vimtex_compiler_method = "latexmk"
      vim.g.vimtex_compiler_latexmk = {
        aux_dir = "",
        out_dir = "",
        callback = 1,
        continuous = 1,
        executable = "latexmk",
        options = {
          "-verbose",
          "-file-line-error",
          "-synctex=1",
          "-interaction=nonstopmode",
        },
      }

      -- Open quickfix on errors without stealing focus; ignore noisy warnings.
      vim.g.vimtex_quickfix_mode = 2
      vim.g.vimtex_quickfix_open_on_warning = 0
      vim.g.vimtex_quickfix_autoclose_after_keystrokes = 2

      -- Clean conceal for math symbols and formatting while keeping section headers readable.
      vim.g.vimtex_syntax_conceal = {
        accents = 1,
        ligatures = 1,
        cites = 1,
        fancy = 1,
        spacing = 1,
        greek = 1,
        math_bounds = 1,
        math_delimiters = 1,
        math_fracs = 1,
        math_super_sub = 1,
        math_symbols = 1,
        sections = 0,
        styles = 1,
      }

      -- Enable fast insert-mode math mappings (e.g. `a -> \alpha, `/ -> \frac{}{}).
      vim.g.vimtex_imaps_enabled = 1
      vim.g.vimtex_indent_on_ampersands = 0

      local group = vim.api.nvim_create_augroup("user_latex_ft", { clear = true })
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        callback = set_snacks_math_hl,
      })
      set_snacks_math_hl()

      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = { "tex", "plaintex", "bib" },
        callback = function(ev)
          vim.opt_local.wrap = true
          vim.opt_local.linebreak = true
          vim.opt_local.breakindent = true
          vim.opt_local.textwidth = 0
          if ev.match ~= "bib" then
            vim.opt_local.conceallevel = 2
          end
          setup_tex_pairs(ev.buf)
        end,
      })

      LazyVim.on_load("mini.pairs", function()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_loaded(buf) then
            setup_tex_pairs(buf)
          end
        end
      end)
    end,
    keys = {
      { "<leader>cp", "<plug>(vimtex-view)", ft = { "tex", "plaintex" }, desc = "PDF View / Forward Search" },
      { "<leader>cP", "<plug>(vimtex-compile)", ft = { "tex", "plaintex" }, desc = "Toggle Continuous Compile" },
      { "<leader>cx", "<plug>(vimtex-clean)", ft = { "tex", "plaintex" }, desc = "Clean LaTeX Aux Files" },
    },
  },

  -- 2. Mason: ensure texlab LSP and tex-fmt formatter are installed
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = { "texlab", "tex-fmt" },
    },
  },

  -- 3. TexLab LSP: completions, citations, labels, chktex diagnostics & SyncTeX forward search
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        texlab = {
          settings = {
            texlab = {
              auxDirectory = ".",
              bibtexFormatter = "tex-fmt",
              chktex = {
                onEdit = false,
                onOpenAndSave = true,
              },
              diagnosticsDelay = 300,
              formatterLineLength = 80,
              forwardSearch = {
                executable = "zathura",
                args = { "--synctex-forward", "%l:1:%f", "%p" },
              },
              latexFormatter = "tex-fmt",
            },
          },
        },
      },
    },
  },

  -- 4. Conform: fast LaTeX and BibTeX formatting via tex-fmt
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        tex = { "tex-fmt" },
        plaintex = { "tex-fmt" },
        bib = { "tex-fmt" },
      },
    },
  },

  -- 5. Snacks.image: inline LaTeX math, figure, and PDF rendering inside Kitty
  {
    "folke/snacks.nvim",
    opts = {
      image = {
        enabled = true,
        doc = {
          enabled = true,
          inline = true,
          float = true,
          max_width = 80,
          max_height = 40,
        },
      },
    },
    keys = {
      {
        "<leader>cm",
        function()
          Snacks.image.hover()
        end,
        ft = { "tex", "plaintex", "markdown" },
        desc = "Preview Math / Image",
      },
    },
  },
}

-- ====================================================================================================
