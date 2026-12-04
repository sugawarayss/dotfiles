--require("base")
require("keymaps")
require("options")

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- nvim-treeのため、netrwを読み込まないようにする
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("lazy").setup("plugins", {
  defaults = {
    lazy = true,
  },
  ui = {
    border = "double",
  },
  performance = {
    rtp = {
      -- % ジャンプは vim-matchup が担うため、同梱の matchit は読まない
      disabled_plugins = { "matchit" },
    },
  },
})
require("vscode_keymap")
