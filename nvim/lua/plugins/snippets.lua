-- ====================================================================================================
-- snippets.lua
-- LuaSnip configuration and custom C & LaTeX snippets.
-- ====================================================================================================

--- Build a clean LaTeX article template snippet for LuaSnip.
---@param ls table LuaSnip module
---@param trigger string Snippet trigger
---@param opts { babel?: string, vut?: boolean, desc: string }
---@return table
local function make_tex_doc_snippet(ls, trigger, opts)
  local s = ls.snippet
  local t = ls.text_node
  local i = ls.insert_node

  local header_lines = {
    "\\documentclass[11pt,a4paper]{article}",
    "",
    "\\usepackage[utf8]{inputenc}",
    "\\usepackage[T1]{fontenc}",
    "\\usepackage{lmodern}",
  }
  if opts.babel then
    table.insert(header_lines, "\\usepackage[" .. opts.babel .. "]{babel}")
  end

  vim.list_extend(header_lines, {
    "\\usepackage[margin=2.5cm]{geometry}",
    "\\usepackage{amsmath,amssymb,mathtools}",
    "\\usepackage{graphicx}",
    "\\usepackage{booktabs}",
    "\\usepackage{microtype}",
  })

  if opts.vut then
    vim.list_extend(header_lines, {
      "\\usepackage{listings}",
      "\\usepackage{xcolor}",
      "\\usepackage{fancyhdr}",
    })
  end

  vim.list_extend(header_lines, {
    "\\usepackage[hidelinks]{hyperref}",
    "",
  })

  if opts.vut then
    vim.list_extend(header_lines, {
      "\\pagestyle{fancy}",
      "\\fancyhf{}",
      "\\lhead{\\textit{VUT FIT}}",
      "\\rhead{Marek Lupt\\'ak (xluptam00)}",
      "\\cfoot{\\thepage}",
      "",
      "\\lstset{",
      "  basicstyle=\\ttfamily\\small,",
      "  breaklines=true,",
      "  frame=single,",
      "  numbers=left,",
      "  numberstyle=\\tiny\\color{gray},",
      "}",
      "",
    })
  end

  table.insert(header_lines, "\\title{")

  local nodes = {
    t(header_lines),
    i(1, opts.vut and "Dokumentácia projektu" or "Názov dokumentu"),
    t({ "}", "\\author{" }),
    i(2, opts.vut and "Marek Lupt\\'ak (xluptam00)" or "Marek Lupt\\'ak"),
    t({ "}", "\\date{\\today}", "", "\\begin{document}", "\\maketitle", "" }),
    i(0),
    t({ "", "", "\\end{document}" }),
  }

  return s({ trig = trigger, desc = opts.desc }, nodes)
end

return {
  {
    "L3MON4D3/LuaSnip",
    opts = function()
      local ls = require("luasnip")
      local s = ls.snippet
      local t = ls.text_node
      local i = ls.insert_node
      local f = ls.function_node
      local fmt = require("luasnip.extras.fmt").fmt
      local rep = require("luasnip.extras").rep

      -- ====================================================================================================
      -- C header snippet
      -- ====================================================================================================

      ls.add_snippets("c", {
        s("vuthdr", {
          t({ "/**", " * Projekt: " }),
          i(1, "IFJ26"),
          t({ "", " * Subor:   " }),
          f(function()
            return vim.fn.expand("%:t") -- Insert the current file name (for example, error.c).
          end),
          t({
            "",
            " * Autor:   Marek Luptak xluptam00",
            " */",
            "",
            "",
          }),
          i(0),
        }),
      })

      -- ====================================================================================================
      -- LaTeX writing snippets
      -- ====================================================================================================

      ls.add_snippets("tex", {
        make_tex_doc_snippet(ls, "skdoc", { babel = "slovak", desc = "Slovak LaTeX article template" }),
        make_tex_doc_snippet(ls, "czdoc", { babel = "czech", desc = "Czech LaTeX article template" }),
        make_tex_doc_snippet(ls, "texdoc", { desc = "English LaTeX article template" }),
        make_tex_doc_snippet(ls, "vutdoc", { babel = "slovak", vut = true, desc = "VUT FIT Slovak report template" }),

        s(
          { trig = "beg", desc = "Begin / End environment" },
          fmt("\\begin{{{}}}\n\t{}\n\\end{{{}}}", { i(1, "env"), i(0), rep(1) })
        ),
        s(
          { trig = "sec", desc = "Section with label" },
          fmt("\\section{{{}}}\\label{{sec:{}}}\n\n{}", { i(1), i(2), i(0) })
        ),
        s(
          { trig = "ssec", desc = "Subsection with label" },
          fmt("\\subsection{{{}}}\\label{{subsec:{}}}\n\n{}", { i(1), i(2), i(0) })
        ),
        s({ trig = "sssec", desc = "Subsubsection with label" }, fmt("\\subsubsection{{{}}}\n\n{}", { i(1), i(0) })),
        s(
          { trig = "fig", desc = "Centered figure with caption and label" },
          fmt(
            "\\begin{{figure}}[htbp]\n\t\\centering\n\t\\includegraphics[width={}\\textwidth]{{{}}}\n\t\\caption{{{}}}\n\t\\label{{fig:{}}}\n\\end{{figure}}\n{}",
            { i(1, "0.85"), i(2, "image.png"), i(3, "Popis obrázka"), i(4, "label"), i(0) }
          )
        ),
        s(
          { trig = "tab", desc = "Booktabs table with caption and label" },
          fmt(
            "\\begin{{table}}[htbp]\n\t\\centering\n\t\\caption{{{}}}\n\t\\label{{tab:{}}}\n\t\\begin{{tabular}}{{{}}}\n\t\t\\toprule\n\t\t{} & {} \\\\\n\t\t\\midrule\n\t\t{} & {} \\\\\n\t\t\\bottomrule\n\t\\end{{tabular}}\n\\end{{table}}\n{}",
            {
              i(1, "Popis tabuľky"),
              i(2, "label"),
              i(3, "ll"),
              i(4, "Stĺpec 1"),
              i(5, "Stĺpec 2"),
              i(6, "a"),
              i(7, "b"),
              i(0),
            }
          )
        ),
        s(
          { trig = "lst", desc = "Code listing block" },
          fmt(
            "\\begin{{lstlisting}}[language={}, caption={{{}}}, label={{lst:{}}}]\n{}\n\\end{{lstlisting}}",
            { i(1, "C"), i(2, "Ukážka kódu"), i(3, "code"), i(0) }
          )
        ),
        s(
          { trig = "eq", desc = "Numbered equation" },
          fmt("\\begin{{equation}}\\label{{eq:{}}}\n\t{}\n\\end{{equation}}", { i(1, "label"), i(0) })
        ),
        s({ trig = "ali", desc = "Align* math block" }, fmt("\\begin{{align*}}\n\t{}\n\\end{{align*}}", { i(0) })),
        s({ trig = "item", desc = "Itemize list" }, fmt("\\begin{{itemize}}\n\t\\item {}\n\\end{{itemize}}", { i(0) })),
        s(
          { trig = "enum", desc = "Enumerate list" },
          fmt("\\begin{{enumerate}}\n\t\\item {}\n\\end{{enumerate}}", { i(0) })
        ),
        s({ trig = "frac", desc = "Fraction" }, fmt("\\frac{{{}}}{{{}}}{}", { i(1), i(2), i(0) })),
        s({ trig = "sum", desc = "Summation" }, fmt("\\sum_{{{}}}^{{{}}}{}", { i(1, "i=1"), i(2, "n"), i(0) })),
        s(
          { trig = "int", desc = "Integral" },
          fmt("\\int_{{{}}}^{{{}}} {} \\, \\mathrm{{d}}{}{}", { i(1, "a"), i(2, "b"), i(3), i(4, "x"), i(0) })
        ),
        s({ trig = "lim", desc = "Limit" }, fmt("\\lim_{{{} \\to {}}}{}", { i(1, "n"), i(2, "\\infty"), i(0) })),
        s({ trig = "bf", desc = "Bold text" }, fmt("\\textbf{{{}}}{}", { i(1), i(0) })),
        s({ trig = "it", desc = "Italic text" }, fmt("\\textit{{{}}}{}", { i(1), i(0) })),
        s({ trig = "tt", desc = "Monospace text" }, fmt("\\texttt{{{}}}{}", { i(1), i(0) })),
        s({ trig = "uv", desc = "Czech/Slovak quotes" }, fmt("\\uv{{{}}}{}", { i(1), i(0) })),
        s({ trig = "href", desc = "Hyperlink" }, fmt("\\href{{{}}}{{{}}}{}", { i(1, "https://"), i(2, "text"), i(0) })),
      })
    end,
  },
}

-- ====================================================================================================
