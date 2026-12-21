-- Rex の設定。~/.config/rex をディレクトリごと config/rex に張る（config/nix/hosts/macbook/dotfiles.nix）。
-- Rex はファイルの変更を自動では読まないので、変えたら `rex config reload`。
-- 中身は config/ に分ける。アクションを先に定義してから、keybinds でキーに割り当てる。
-- 見た目と通知は init.lua では設定できないので、apply_appearance アクションをコマンドパレットから実行する。

require("config.actions.float")
require("config.actions.open_url")
require("config.actions.projects")
require("config.actions.layout")
require("config.actions.appearance")
require("config.actions.navigate")
require("config.keybinds")
