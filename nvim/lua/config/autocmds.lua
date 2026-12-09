-- ====================================================================================================
-- autocmds.lua
-- User Neovim autocommands loaded after LazyVim's default autocommands.
-- ====================================================================================================

local group = vim.api.nvim_create_augroup("user_markdown_ft", { clear = true })

-- Override LazyVim's wrap_spell autocmd for Markdown: disable spellcheck clutter and wrap cleanly.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "markdown", "markdown.mdx" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
    vim.opt_local.textwidth = 0
    vim.opt_local.spell = false
  end,
})

-- ====================================================================================================
