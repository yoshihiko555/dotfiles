{ ... }:
{
  # comma（`, <command>`）+ nix-index。未インストールの CLI を
  # インストールせず即実行する。
  #
  # モジュール本体（nix-index-database.homeModules.nix-index）の配線は
  # flake.nix 側（darwin 2 台は commonModules の sharedModules、wsl は
  # homeConfigurations.wsl の modules）。ここではオプションのみ設定する。
  programs.nix-index.enable = true;
  programs.nix-index-database.comma.enable = true;
}
