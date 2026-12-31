{ ... }:
{
  # 新しい Mac でも同じ使い勝手にするための設定。値は 2027-01-01 時点の MBP のもの。
  # システム設定で変えても次の switch でここの値に戻るため、変えるときはここを直す。
  system.defaults = {
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      AppleShowAllExtensions = true;
      # アプリを切り替えても、そのウィンドウがある操作スペースへは移らない
      AppleSpacesSwitchOnActivate = false;
      InitialKeyRepeat = 15;
      KeyRepeat = 2;
      # F1〜F12 を標準のファンクションキーとして使う
      "com.apple.keyboard.fnState" = true;
      "com.apple.swipescrolldirection" = true;
    };

    dock = {
      autohide = true;
      magnification = false;
      mru-spaces = false;
      tilesize = 60;
    };

    finder = {
      FXPreferredViewStyle = "clmv";
      ShowExternalHardDrivesOnDesktop = true;
      ShowHardDrivesOnDesktop = false;
      ShowPathbar = true;
      ShowRemovableMediaOnDesktop = true;
      ShowStatusBar = true;
    };

    # タップでクリック
    trackpad.Clicking = true;
  };
}
