{ ... }:
{

  homebrew.taps = [
    "coderabbitai/tap" # git-gtr
    "morantron/tmux-fingers" # tmux-fingers
    "nikitabobko/tap" # aerospace
    "yoshihiko555/nudge" # 自作 tap（Nudge の cask nudge-notion）
  ];

  # nixpkgs 未収録 or 追従が遅く brew に残す formula（PHASE-3-2-BREW-INVENTORY.md）
  homebrew.brews = [
    "agent-browser" # nixpkgs 版はバージョン追従が遅い（AI 系は brew 残留方針）
    "cliproxyapi" # 自前 API プロキシ、launchd 常駐
    "coderabbitai/tap/git-gtr"
    # hunk: エージェントが書いた変更セットをまとめて読むための review-first diff TUI。
    # 試用中。見送る場合はこの行を消せば次の switch で消える。
    "hunk"
    "morantron/tmux-fingers/tmux-fingers"
  ];

  homebrew.casks = [
    "1password-cli"
    "aerospace"
    "claude-code@latest"
    "codex"
    "codexbar"
    "easydict"
    "font-udev-gothic-nf"
    "ghostty"
    "hiddenbar"
    "orbstack"
    "proxy-audio-device"
    # rex-app: エージェント向けのターミナル（Superlogical）。休止中で、アプリだけ残して
    # サーバーは止めてある。skill と hook は「Rex の連携を退避」のコミットを revert すると戻る。
    # 見送る場合はこの行、shell/zshenv の REX_BIN_DIR の段、dotfiles.nix の rex の行と config/rex を消す。
    "rex-app"
    "tablepro"
    # terminal-browser: Chromium を Kitty graphics でペインに描くブラウザ
    "terminal-browser"
    "wezterm@nightly"
    "zed"
    "yoshihiko555/nudge/nudge-notion"
  ];
}
