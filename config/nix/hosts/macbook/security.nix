{ ... }:
{
  # `security.pam.services.sudo_local.touchIdAuth` は**意図的に宣言しない**。
  # macOS 26.5.2 では宣言しても sudo が指紋を要求せず、パスワード入力欄だけの
  # GUI ダイアログが出る。CLI でのパスワード入力より不便なため外している。
  # 検証の詳細は ROADMAP 4-8 節。OS 側で挙動が変わったら再検討する。

  system.defaults.loginwindow.GuestEnabled = false;

  system.defaults.screensaver = {
    askForPassword = true;
    askForPasswordDelay = 0;
  };

  # Application Firewall は宣言しない。MBP は現在無効で、有効化は実挙動の変化を伴うため、
  # 常用ネットワークサービスの洗い出しが先に要る。
}
