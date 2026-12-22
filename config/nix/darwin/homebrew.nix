{ config, ... }:
{
  homebrew.enable = true;

  homebrew.onActivation = {
    autoUpdate = false;
    # 宣言にない formula/cask を自動削除し、「宣言と実態のズレを構造的に防ぐ」
    # （ADR-20260730-0003 の主目的）。
    cleanup = "zap";
    extraEnv = {
      HOMEBREW_NO_UPDATE_REPORT_NEW = "1";
      HOMEBREW_NO_ENV_HINTS = "1";
      # サードパーティ tap（coderabbitai/tap 等）の formula / cask ロードが
      # "untrusted tap" エラーで拒否されるのを避ける。下の brewTapTrust が trust.json を
      # 用意するが、activation の順序は brew bundle → home-manager のため、
      # 初回 switch の bundle 時点ではまだ無い。よってこの設定は残す。
      HOMEBREW_NO_REQUIRE_TAP_TRUST = "1";
    };
  };

  # 共存方針: CLI = Nix、brew は cask + nixpkgs 未収録専用。
  # 共通層に置くのは 2 台以上で使うものだけ（ADR-0004 ルール 3）。
  homebrew.taps = [ ];
  homebrew.brews = [
    # herdr: 常用のターミナルワークスペースマネージャ（ADR-20260922-0001）。
    # cleanup = "zap" のため、ここに書かないと switch のたびに削除される。
    "herdr"
  ];

  # 対話利用の brew（switch 経路ではない）は、~/.homebrew/trust.json に信頼済み tap が
  # 無いと "Refusing to load cask ... from untrusted tap" で落ちる。上の
  # HOMEBREW_NO_REQUIRE_TAP_TRUST は brew bundle の env にしか効かないため、
  # 宣言済み tap の trust を switch に取り込む。
  #
  # trust.json は brew が所有者・パーミッションを検証したうえで 0600 の実ファイルとして
  # 原子的に書き換える（symlink 先が /nix/store だと書き込み拒否）ため、home.file では
  # 配線できない。宣言済み tap を毎 switch で `brew trust --tap` に流し込み、実ファイル側を
  # 宣言へ追従させる方式を採る。
  #
  # - 追加のみ。宣言から消えた tap の untrust はしない（手動 trust を巻き込んで剥がすため）
  # - 既に信頼済みなら brew 側が no-op を返すので毎回実行してよい
  # - tap 未宣言のホスト（hermes）では中身が空になり実質 no-op
  home-manager.users.${config.hostSpec.username} =
    { lib, ... }:
    {
      home.activation.brewTapTrust = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        brew_bin="${config.homebrew.prefix}/bin/brew"
        declared_taps=( ${lib.escapeShellArgs (map (tap: tap.name) config.homebrew.taps)} )

        if [ -x "$brew_bin" ] && [ ''${#declared_taps[@]} -gt 0 ]; then
          for tap in "''${declared_taps[@]}"; do
            # --quiet で「Trusted / Already trusted」の定型出力だけを落とす（失敗時の
            # stderr は残す）。失敗しても switch 全体は止めない。
            # ~/.homebrew と trust.json は brew 側が 0700 / 0600 で自前に作るため、
            # ここでディレクトリを用意する必要はない（実測確認済み）。
            run --quiet env HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ENV_HINTS=1 \
              "$brew_bin" trust --tap "$tap" \
              || echo "brewTapTrust: $tap の trust に失敗しました" >&2
          done
        fi
      '';
    };
}
