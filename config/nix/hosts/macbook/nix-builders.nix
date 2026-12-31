{ ... }:
{
  # hermes（M4 Mac mini, 常時稼働）を distributed build のビルドマシンとして登録し、
  # MBP のビルド負荷を逃がす。
  #
  # nix-daemon は root 権限で SSH 接続するため、root の SSH 設定に依存しない構成にする:
  #   1. builder 専用鍵を使う（個人鍵 ~/.ssh/id_ed25519_macmini を root に流用しない。
  #      漏洩時の影響範囲を鍵ごとに限定するため）
  #   2. sshKey は絶対パス、hostName は IP 直書きにし、root の ~/.ssh/config を経由しない
  #   3. known_hosts の初回登録問題は publicHostKey（ホスト公開鍵の base64）で回避する
  #
  # 鍵の生成・配置と hermes 側 authorized_keys への登録は手で行う（sudo が必要）。

  nix.buildMachines = [
    {
      hostName = "192.168.1.100";
      sshUser = "agent";
      # nix-daemon（root）が使う builder 専用鍵。ストア内ではなくローカル
      # ファイルシステム上の絶対パスでなければならない。
      sshKey = "/var/root/.ssh/id_ed25519_hermes_builder";
      system = "aarch64-darwin";
      # hermes の実コア数（sysctl -n hw.ncpu）
      maxJobs = 10;
      # M4（10 コア）と M1 Pro（8 コア = 6P+2E）の世代差・コア数差からの見積り。
      # 実測値ではないため、運用しながら見直す。
      speedFactor = 2;
      # hermes の実際の system-features（nix.conf）とそのまま整合させる。
      supportedFeatures = [
        "apple-virt"
        "benchmark"
        "big-parallel"
        "nixos-test"
      ];
      # ssh-ng: 旧 ssh より並列度・再開性に優れるため優先する。
      # 接続に問題が出た場合は "ssh" に戻す。
      protocol = "ssh-ng";
      # hermes の /etc/ssh/ssh_host_ed25519_key.pub をファイル全体のまま base64 化した値
      # （鍵の一部だけを切り出したものではない）。macOS の base64 に -w0 は無いため
      # `base64 | tr -d '\n'` で作る。
      publicHostKey = "c3NoLWVkMjU1MTkgQUFBQUMzTnphQzFsWkRJMU5URTVBQUFBSUpLNEROQStmcnJjMlNpdlQ3K1lqKzdLQVcrRHBMd1JOVHFzYXJaMWJ6Z2kgCg=="; # gitleaks:allow
    }
  ];

  # buildMachines を宣言しただけでは有効化されない。false のとき nix-darwin が
  # nix.settings.builders を null へ上書きし、/etc/nix/machines が存在しても無視される。
  nix.distributedBuilds = true;

  nix.settings = {
    # hermes がビルド成果物を取得する際、MBP を経由せず直接バイナリキャッシュ
    # （substituters）から取得させる。送り手（MBP）側の設定なので共通層には置かない。
    builders-use-substitutes = true;
  };
}
