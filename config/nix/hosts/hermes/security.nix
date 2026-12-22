{ ... }:
{

  system.defaults.loginwindow.GuestEnabled = false;

  system.defaults.screensaver = {
    askForPassword = true;
    askForPasswordDelay = 0;
  };

  # Application Firewall。allowSigned は built-in software、allowSignedApp は
  # ダウンロードした署名済みソフトの着信許可。
  #
  # blockAllIncoming は絶対に宣言しない。true にすると per-app 許可（miniserve 等）を無視して
  # 受信を全遮断し、SSH ごとリモートからロックアウトされる。未宣言（= null）なら
  # nix-darwin は `setblockall` を呼ばず、既存の per-app 許可に触れない。
  networking.applicationFirewall = {
    enable = true;
    enableStealthMode = true;
    allowSigned = true;
    allowSignedApp = false;
  };
}
