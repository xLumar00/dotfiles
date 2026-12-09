-- ====================================================================================================
-- markdown.lua
-- Clean Markdown editing with Alduin-native colors, render-markdown.nvim icons/checkboxes,
-- subtle SpellBad underlines, and markdownlint-cli2 disabled.
-- ====================================================================================================

--- Apply Alduin-harmonious Markdown text highlights and non-intrusive Spell underlines
--- without altering Alduin's GUI colors or transparent window backgrounds.
local function apply_markdown_highlights()
  local set = vim.api.nvim_set_hl

  -- Subtle spell underlines (no bright #ff0000 red foreground if spell is toggled on).
  set(0, "SpellBad", { fg = "NONE", bg = "NONE", sp = "#af5f5f", undercurl = true })
  set(0, "SpellCap", { fg = "NONE", bg = "NONE", sp = "#dfaf87", undercurl = true })
  set(0, "SpellLocal", { fg = "NONE", bg = "NONE", sp = "#87afaf", undercurl = true })
  set(0, "SpellRare", { fg = "NONE", bg = "NONE", sp = "#af875f", undercurl = true })

  -- Headings: distinct Alduin tones with bold text and transparent backgrounds.
  local heading_colors = {
    "#ffdf87", -- H1: Alduin warm gold (String fg)
    "#dfaf87", -- H2: Alduin soft orange (Title)
    "#87afaf", -- H3: Alduin sage cyan (Identifier)
    "#af8787", -- H4: Alduin dusty rose (Constant)
    "#87875f", -- H5: Alduin olive moss (Comment)
    "#af875f", -- H6: Alduin muted bronze (Type)
  }

  set(0, "@markup.heading", { fg = "#dfaf87", bold = true })
  set(0, "@markup.heading.markdown", { fg = "#dfaf87", bold = true })
  for i, fg in ipairs(heading_colors) do
    set(0, ("@markup.heading.%d.markdown"):format(i), { fg = fg, bold = true })
    set(0, ("RenderMarkdownH%d"):format(i), { fg = fg, bold = true })
    set(0, ("RenderMarkdownH%dBg"):format(i), { bg = "NONE" })
  end

  -- Inline emphasis & prose elements.
  set(0, "@markup.strong", { fg = "#f2e5bc", bold = true })
  set(0, "@markup.italic", { fg = "#dfaf87", italic = true })
  set(0, "@markup.strikethrough", { fg = "#878787", strikethrough = true })

  -- Code blocks and inline code pills.
  set(0, "RenderMarkdownCode", { bg = "#202020" })
  set(0, "RenderMarkdownCodeBorder", { bg = "#202020" })
  set(0, "RenderMarkdownCodeInfo", { fg = "#87875f", italic = true })
  set(0, "RenderMarkdownCodeFallback", { fg = "#dfaf87" })
  set(0, "@markup.raw", { fg = "#dfaf87" })
  set(0, "@markup.raw.markdown_inline", { fg = "#dfaf87", bg = "#262626" })
  set(0, "RenderMarkdownCodeInline", { fg = "#dfaf87", bg = "#262626" })
  set(0, "RenderMarkdownInlineHighlight", { fg = "#1c1c1c", bg = "#dfaf87", bold = true })

  -- Links.
  set(0, "@markup.link", { fg = "#87afaf" })
  set(0, "@markup.link.label", { fg = "#87afaf", underline = true })
  set(0, "@markup.link.label.markdown_inline", { fg = "#87afaf", underline = true })
  set(0, "@markup.link.url", { fg = "#87875f", italic = true })
  set(0, "RenderMarkdownLink", { fg = "#87afaf" })
  set(0, "RenderMarkdownLinkTitle", { fg = "#87afaf", underline = true })
  set(0, "RenderMarkdownWikiLink", { fg = "#87afaf", underline = true })

  -- Lists & checkboxes.
  set(0, "@markup.list", { fg = "#af875f" })
  set(0, "@markup.list.markdown", { fg = "#af875f" })
  set(0, "RenderMarkdownBullet", { fg = "#af875f" })
  set(0, "@markup.list.unchecked", { fg = "#af875f" })
  set(0, "@markup.list.checked", { fg = "#87875f" })
  set(0, "RenderMarkdownUnchecked", { fg = "#af875f" })
  set(0, "RenderMarkdownChecked", { fg = "#87875f" })
  set(0, "RenderMarkdownTodo", { fg = "#dfaf87" })

  -- Blockquotes & callouts.
  set(0, "@markup.quote", { fg = "#bcb69a", italic = true })
  set(0, "RenderMarkdownQuote", { fg = "#af875f" })
  set(0, "RenderMarkdownQuote1", { fg = "#af875f" })
  set(0, "RenderMarkdownQuote2", { fg = "#87afaf" })
  set(0, "RenderMarkdownQuote3", { fg = "#af8787" })
  set(0, "RenderMarkdownQuote4", { fg = "#87875f" })
  set(0, "RenderMarkdownQuote5", { fg = "#dfaf87" })
  set(0, "RenderMarkdownQuote6", { fg = "#878787" })
  set(0, "RenderMarkdownInfo", { fg = "#87afaf" })
  set(0, "RenderMarkdownSuccess", { fg = "#87875f" })
  set(0, "RenderMarkdownHint", { fg = "#af8787" })
  set(0, "RenderMarkdownWarn", { fg = "#dfaf87" })
  set(0, "RenderMarkdownError", { fg = "#af5f5f" })

  -- Tables, horizontal rules, and inline math.
  set(0, "RenderMarkdownDash", { fg = "#585858" })
  set(0, "RenderMarkdownTableHead", { fg = "#dfaf87", bold = true })
  set(0, "RenderMarkdownTableRow", { fg = "#6c6c6c" })
  set(0, "@markup.math", { fg = "#ffdf87" })
  set(0, "RenderMarkdownMath", { fg = "#ffdf87" })

  -- Refresh render-markdown derived highlight caches when the plugin is loaded.
  if package.loaded["render-markdown.core.colors"] then
    require("render-markdown.core.colors").reload()
  end
end

return {
  -- 1. Disable noisy markdownlint-cli2 diagnostics in nvim-lint.
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.markdown = {}
      opts.linters_by_ft["markdown.mdx"] = {}
    end,
  },

  -- 2. Remove markdownlint-cli2 from conform.nvim formatters for Markdown.
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      for _, ft in ipairs({ "markdown", "markdown.mdx" }) do
        if type(opts.formatters_by_ft[ft]) == "table" then
          opts.formatters_by_ft[ft] = vim.tbl_filter(function(name)
            return name ~= "markdownlint-cli2"
          end, opts.formatters_by_ft[ft])
        end
      end
    end,
  },

  -- 3. Tune render-markdown.nvim with Alduin colors, icons, checkboxes, and rounded tables.
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "markdown.mdx", "norg", "rmd", "org", "codecompanion" },
    init = function()
      local group = vim.api.nvim_create_augroup("user_markdown_highlights", { clear = true })
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        callback = apply_markdown_highlights,
      })
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "TransparentClear",
        callback = apply_markdown_highlights,
      })
      apply_markdown_highlights()
    end,
    opts = {
      file_types = { "markdown", "markdown.mdx", "norg", "rmd", "org", "codecompanion" },
      completions = {
        blink = { enabled = true },
      },
      -- Snacks.image handles inline LaTeX math rendering inside Kitty.
      latex = {
        enabled = false,
      },
      heading = {
        sign = false,
        position = "inline",
        icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
        backgrounds = {},
      },
      code = {
        sign = false,
        width = "block",
        left_pad = 2,
        right_pad = 2,
        border = "thin",
      },
      bullet = {
        icons = { "●", "○", "◆", "◇" },
      },
      checkbox = {
        enabled = true,
        unchecked = { icon = "󰄱 " },
        checked = { icon = "󰱒 " },
        custom = {
          todo = { raw = "[-]", rendered = "󰥔 ", highlight = "RenderMarkdownTodo" },
        },
      },
      pipe_table = {
        preset = "round",
        style = "full",
      },
      dash = {
        icon = "─",
      },
    },
    config = function(_, opts)
      require("render-markdown").setup(opts)
      apply_markdown_highlights()
      -- Use <leader>uR so <leader>um stays dedicated to Toggle Minimap.
      Snacks.toggle({
        name = "Render Markdown",
        get = require("render-markdown").get,
        set = require("render-markdown").set,
      }):map("<leader>uR")
    end,
  },
}

-- ====================================================================================================
