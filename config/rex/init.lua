-- Rex の設定。~/.config/rex/init.lua に張る（config/nix/hosts/macbook/dotfiles.nix）。
-- Rex はファイルの変更を自動では読まないので、変えたら `rex config reload`。
-- キーは Rex の既定を変えず、空いているキーと Ctrl+Q で始まる続け押しだけに割り当てる。

local terminal = "com.superlogical.terminal"

-- フォーカスしているペインのフォアグラウンドのプロセスがいるディレクトリ
local function focused_cwd(ctx)
  local p = rex.block.call(terminal, "process", { block_id = ctx.block_id })
  return p and p.foreground and p.foreground.cwd or nil
end

rex.action{
  name  = "lazygit_float",
  title = "lazygit をフローティングで開く",
  run   = function(ctx)
    local _, err = rex.session.new_layer{
      bounds = { 0.1, 0.1, 0.8, 0.8 },
      layout = rex.layout.block{
        flavor  = terminal .. ".shell",
        options = { command = { "lazygit" }, cwd = focused_cwd(ctx) },
      },
      focus = true,
    }
    if err ~= nil then error(err, 0) end
  end,
}

rex.bind("ctrl+shift+g", "lazygit_float")
rex.bind("ctrl+q>g", "lazygit_float")
-- Ctrl+Q は続け押しの 1 打目になり端末に届かないので、2 回押しで送る
rex.bind("ctrl+q>ctrl+q", "pane.send_key", { key = "ctrl+q" })
