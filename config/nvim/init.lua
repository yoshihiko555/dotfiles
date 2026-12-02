-- Leader keys (must be set before lazy.nvim)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Core settings (loaded before lazy.nvim so editor works even if lazy breaks)
require("core.options")
require("core.keymaps")
-- 0.12 の試験的なメッセージ UI。長いメッセージで「Press ENTER」の待ちを出さない
pcall(function()
  require("vim._core.ui2").enable({})
end)
-- Claude CLI 連携（自作ミニプラグイン）
require("ai.claude").setup()
-- Bootstrap lazy.nvim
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

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = { enabled = false },
  -- luarocks を要るプラグインは無い（checkhealth の hererocks エラーを出さない）
  rocks = { enabled = false },
})
