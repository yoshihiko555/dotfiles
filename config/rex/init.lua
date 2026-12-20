-- Rex の設定。~/.config/rex をディレクトリごと config/rex に張る（config/nix/hosts/macbook/dotfiles.nix）。
-- Rex はファイルの変更を自動では読まないので、変えたら `rex config reload`。
-- 中身は config/ に分ける。アクションを先に定義してから、keybinds でキーに割り当てる。

require("config.actions.lazygit")
require("config.keybinds")
