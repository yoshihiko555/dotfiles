{ ... }:
{
  homebrew.brews = [ ];

  # ヘッドレス運用だが、たまに GUI で使う実態があるため cask も宣言管理する。
  homebrew.casks = [
    "1password"
    "1password-cli"
    "codex"
    "ghostty"
    "google-chrome"
    "orbstack"
    "zed"
  ];
}
