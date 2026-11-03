-- ====================================================================================================
-- lazy.lua
-- Bootstrap lazy.nvim and configure LazyVim.
-- ====================================================================================================

-- Bootstrap lazy.nvim if it is not installed.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)


-- ====================================================================================================
-- Plugin specification
-- ====================================================================================================

require("lazy").setup({
  spec = {
    -- Add LazyVim and import its plugins.
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    -- Import and override with user plugins.
    { import = "plugins" },
  },
  defaults = {
    -- By default, only LazyVim plugins are lazy-loaded; custom plugins load during startup.
    -- Set this to true to lazy-load all custom plugins by default.
    lazy = false,
    -- Keep version=false because many plugins with version support have outdated releases.
    version = false, -- Always use the latest git commit.
  },
  install = { colorscheme = { "honeywell" } },
  checker = {
    enabled = true, -- Check for plugin updates periodically.
    notify = false, -- Do not notify on update.
  }, -- Automatically check for plugin updates.
  performance = {
    rtp = {
      -- Disable unused runtime plugins.
      disabled_plugins = {
        "gzip",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})


-- ====================================================================================================
