{ ... }:
{
  # MacBook Pro（メイン開発機）のホスト定義。
  # このファイルは hostSpec と目次（imports）のみ。実体は機能群ごとのファイルに分割:
  #   homebrew.nix — cask + brew 残留 formula（棚卸しは PHASE-3-2-BREW-INVENTORY.md）
  #   packages.nix — MBP 固有 CLI（棚卸しは PHASE-3-2-CLI-INVENTORY.md）
  #   dotfiles.nix — MBP 固有の設定配線と、アプリが書き込む設定の drift 保護
  #   aerospace.nix — AeroSpace 常用に必要な macOS defaults
  #   macos-defaults.nix — キーボード・Dock・Finder の設定
  #   security.nix — loginwindow / screensaver
  #   nix-builders.nix — hermes を distributed build のビルドマシンに登録
  #   nix-gc.nix — Nix store の自動 GC（hermes と同一設定）
  #   hermes-dashboard.nix — Mac mini の dashboard への SSH トンネル
  #   remote-access.nix — モバイルからの接続に使う Tailscale
  #   zsh.nix — /etc/zshrc の compinit / promptinit を止める（sheldon に一本化）
  imports = [
    ./homebrew.nix
    ./packages.nix
    ./dotfiles.nix
    ./aerospace.nix
    ./macos-defaults.nix
    ./security.nix
    ./nix-builders.nix
    ./nix-gc.nix
    ./remote-access.nix
    ./hermes-dashboard.nix
    ./zsh.nix
  ];

  hostSpec = {
    hostName = "macbook";
    username = "yoshihiko";
    homeDirectory = "/Users/yoshihiko";
    dotfilesDir = "/Users/yoshihiko/ghq/github.com/yoshihiko555/dotfiles";
  };
}
