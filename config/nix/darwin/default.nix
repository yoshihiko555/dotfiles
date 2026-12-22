{ config, ... }:
{
  # darwin ホスト（hermes / macbook）共通のシステム層。
  # WSL2（standalone home-manager）はこの層を通らない。
  # 3 台共通のユーザー環境は home/ に置く（層の設計は ADR-0004）。
  imports = [ ./homebrew.nix ];

  # nix-darwin が nix.conf を管理下に置くため、必要な設定はここで明示しないと失われる。
  # 特に experimental-features を落とすと flake が評価できなくなり、
  # 次回以降 switch できなくなるので必須。
  nix.settings = {
    extra-experimental-features = [
      "nix-command"
      "flakes"
    ];
    always-allow-substitutes = true;
    max-jobs = "auto";
    extra-nix-path = "nixpkgs=flake:nixpkgs";
    # 作業ユーザーが substituter の指定や flake の信頼設定を行えるようにする。
    # root は nix-darwin が既定で含めるため、ここには書かない（書くと重複する）。
    trusted-users = [ config.hostSpec.username ];
  };

  # /etc/zshenv 経由で nix-darwin の PATH 設定（/run/current-system/sw/bin 等）を
  # 通すために有効化する。zsh 自体の初期化ロジックは shell/zshenv 側に一本化している。
  # 既定では /etc/zshrc が compinit / promptinit も行う（macbook は hosts/macbook/zsh.nix で停止）。
  programs.zsh.enable = true;

  # shell/zshenv は `${DOTFILES:-$HOME/ghq/...}` とデフォルト値参照のため、
  # /etc 側で先に export しておけば dotfiles 側の記述を変更せずに済む。
  environment.variables.DOTFILES = config.hostSpec.dotfilesDir;

  # nix-darwin は environment.variables.EDITOR に `nano` を mkDefault で入れるため、
  # 明示しないと git 以外（crontab -e / gh / 各種 CLI）が nano で開く。
  # git は config/git/config の core.editor で既に nvim。
  environment.variables.EDITOR = "nvim";

  system.primaryUser = config.hostSpec.username;
  users.users.${config.hostSpec.username} = {
    name = config.hostSpec.username;
    home = "/Users/${config.hostSpec.username}";
  };

  # 新規導入時の最新値。以後は変更しない方針。
  system.stateVersion = 7;

  # 既存ホスト名 (mac-mini 等) を変更しないため、networking.hostName は設定しない。
}
