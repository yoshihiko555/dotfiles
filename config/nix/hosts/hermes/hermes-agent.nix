{ config, lib, ... }:
let
  dotfilesDir = config.hostSpec.dotfilesDir;
in
{
  # Hermes Agent の基盤一式（Phase 3-1b で brew から移行、2026-08-01）。
  # gateway 本体（ai.hermes.gateway）は hermes-agent 側の管理に残しており、
  # ここでは dashboard / LLM / News 配信と gateway が必要とする CLI の橋渡しを宣言する。

  # op（1Password CLI）は unfree ライセンスのため個別に許可する（全面許可はしない）。
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "1password-cli" ];

  home-manager.users.agent =
    { config, pkgs, ... }:
    let
      mkLink = path: config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/${path}";
    in
    {
      # CLI としても叩けるように per-user profile へ導入
      home.packages = with pkgs; [
        llama-cpp
        llama-swap
        miniserve
        rclone # Google Drive バックアップ（hermes-managements の ops-runbook 参照）
        # Hermes の browser_vault がログイン情報を取り出す。Hermes 側は
        # vault.onepassword.binary_path で /etc/profiles/per-user/agent/bin/op を指す。
        _1password-cli
      ];

      # llama-swap の設定。cmd の llama-server は裸のコマンド名で書き、
      # 実体は下記 launchd サービスの PATH（Nix ストアの llama-cpp）から解決する。
      # これによりストアパス補間が不要になり、mkOutOfStoreSymlink 原則
      # （編集即反映）を維持できる。
      xdg.configFile."llama-swap/config.yaml".source =
        mkLink "config/nix/hosts/hermes/llama-swap-config.yaml";

      # ai.hermes.gateway（Hermes Agent 本体、hermes-agent 側管理の launchd）の
      # PATH は ~/.local/bin を含むが Nix の per-user profile を含まない。
      # gateway が gh を発見できるよう、安定パス（/etc/profiles/per-user）への
      # symlink を ~/.local/bin に置く。plist が再生成されても壊れない。
      home.file.".local/bin/gh".source =
        config.lib.file.mkOutOfStoreSymlink "/etc/profiles/per-user/agent/bin/gh";

      # MBP から SSH トンネル経由で使う管理画面。Discord gateway は別サービス。
      launchd.agents."com.hermes.dashboard" = {
        enable = true;
        config = {
          Label = "com.hermes.dashboard";
          ProgramArguments = [
            "/Users/agent/.hermes/hermes-agent/.hermes/bin/hermes"
            "dashboard"
            "--host"
            "127.0.0.1"
            "--port"
            "9119"
            "--no-open"
            "--skip-build"
          ];
          WorkingDirectory = "/Users/agent/.hermes";
          EnvironmentVariables = {
            HERMES_HOME = "/Users/agent/.hermes";
            HERMES_DISABLE_LAZY_INSTALLS = "1";
            PATH = "/Users/agent/.local/bin:/etc/profiles/per-user/agent/bin:/usr/bin:/bin:/usr/sbin:/sbin";
          };
          RunAtLoad = true;
          KeepAlive = true;
          ThrottleInterval = 30;
          # Hermes 自身の gui.log（10 MiB × 本体 + 5 世代）へ記録する。
          StandardOutPath = "/dev/null";
          StandardErrorPath = "/dev/null";
        };
      };

      # Hermes の browser ツールが接続する常駐 Chrome（管理部の browser.cdp_url）。
      # 9222 は月次の Suica 常駐（monthly-office の suica_host.py）が使うので 9223。
      # 接続用のポートは Chrome の既定で 127.0.0.1 だけに開く。
      # 既定プロファイルでは接続用のポートが開かないため、専用の user-data-dir を使う。
      # ログインはオーナーが VNC でこのブラウザに対して行う。
      launchd.agents."com.hermes.browser" = {
        enable = true;
        config = {
          Label = "com.hermes.browser";
          ProgramArguments = [
            "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
            "--remote-debugging-port=9223"
            "--user-data-dir=/Users/agent/.hermes/chrome-debug"
            "--no-first-run"
            "--no-default-browser-check"
          ];
          RunAtLoad = true;
          KeepAlive = true;
          ThrottleInterval = 30;
          ProcessType = "Interactive";
          StandardOutPath = "/Users/agent/Library/Logs/hermes-browser.log";
          StandardErrorPath = "/Users/agent/Library/Logs/hermes-browser.err";
        };
      };

      # 旧 ~/Library/LaunchAgents/com.user.llama-swap.plist（手書き）を置き換える宣言。
      # Label / ログパス / KeepAlive は旧 plist と同一に保つ。
      launchd.agents."com.user.llama-swap" = {
        enable = true;
        config = {
          Label = "com.user.llama-swap";
          ProgramArguments = [
            "${pkgs.llama-swap}/bin/llama-swap"
            "--config"
            "/Users/agent/.config/llama-swap/config.yaml"
            "--listen"
            "127.0.0.1:8080"
          ];
          RunAtLoad = true;
          KeepAlive = true;
          ProcessType = "Interactive";
          StandardOutPath = "/Users/agent/Library/Logs/llama-swap.log";
          StandardErrorPath = "/Users/agent/Library/Logs/llama-swap.err";
          EnvironmentVariables = {
            # config.yaml の cmd（裸の llama-server）はこの PATH で解決される
            PATH = "${pkgs.llama-cpp}/bin:/usr/bin:/bin:/usr/sbin:/sbin";
          };
        };
      };

      # 旧 ~/Library/LaunchAgents/com.hermes.miniserve.plist（手書き）を置き換える宣言。
      launchd.agents."com.hermes.miniserve" = {
        enable = true;
        config = {
          Label = "com.hermes.miniserve";
          ProgramArguments = [
            "${pkgs.miniserve}/bin/miniserve"
            "--port"
            "18080"
            "--interfaces"
            "0.0.0.0"
            "--hidden"
            "--title"
            "Hermes News"
            # index.html があるディレクトリは一覧の代わりにそれを返す（ルートは Hermes ホーム）。
            "--index"
            "index.html"
            "/Users/agent/.hermes/data/news-pipeline/reviews"
          ];
          RunAtLoad = true;
          KeepAlive = true;
          StandardOutPath = "/tmp/com.hermes.miniserve.log";
          StandardErrorPath = "/tmp/com.hermes.miniserve.err";
        };
      };
    };
}
