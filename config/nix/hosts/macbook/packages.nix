{
  config,
  pkgs,
  lib,
  takt,
  treefmtWrapper,
  ...
}:
let
  # takt list の削除は worktree タスクのブランチを -d で消すため、squash merge 済みだと残る。-D で消す。
  # 詳細・撤回手順は patches/README.md。
  taktPackage = (takt.packages.${pkgs.stdenv.hostPlatform.system}.default).overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      patch -p1 -d "$out/lib/node_modules/takt" \
        < ${../../patches/takt-list-delete-squashed-branch.patch}
    '';
  });
in
{
  # MBP 固有の CLI パッケージ（棚卸し: PHASE-3-2-CLI-INVENTORY.md）。
  # ADR-0004 ルール 3 に従い、まず使うホストの hosts/macbook/ に置く。
  # hermes でも使い始めたら home/packages.nix（共通層）へ昇格する。

  # agy（antigravity-cli）と pen-cli は unfree ライセンスのため個別に許可する。
  # allowUnfree = true の全面許可はせず、対象を明示する。
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "antigravity-cli"
      "pen-cli"
    ];

  home-manager.users.${config.hostSpec.username}.home.packages =
    (with pkgs; [
      go-task # 日常運用のタスクランナー
      taplo # MCP 共通管理での TOML 読み取り・検証
      opencode
      sheldon
      switchaudio-osx

      bat # fzf のファイルプレビュー
      delve # Neovim の Go デバッグ。Go ランタイムは引き続き mise で管理
      python3Packages.debugpy # Neovim の Python デバッグ（debugpy-adapter）。実行する Python はプロジェクトの venv
      vscode-js-debug # Neovim の TypeScript / JavaScript デバッグ（js-debug）。Node は内包版を使う
      imagemagick # Neovim の snacks.image で画像の変換・サイズ取得に使用
      resvg # SVG→PNG ラスタライザ。logo-design スキルの export.sh が最優先で検出する
      pi-coding-agent # pi（コーディングエージェント）
      # 業務用の Docker 実行環境。個人開発は OrbStack（homebrew cask）を使い、2 つを併用する。
      # docker CLI / compose は nixpkgs から入れず、OrbStack が置く /usr/local/bin/docker を使う
      # （CLI が 2 つ並ぶのを避けるため）。colima のラッパーは内部用に nixpkgs の docker を
      # 持つが、シェルの PATH には出ない
      colima

      # PDF 処理 CLI（pdftotext / pdfimages 等）
      poppler-utils

      # sops / age。使うとしたら MBP 起点になるためここに置く。
      # 2 台以上で使い始めたら home/packages.nix へ昇格する（ADR-20260801-0004 ルール 3）
      age
      sops

      # --- フォーマッタ・リンタ（ADR-20260924-0004）---
      # プロジェクトにローカル版があればそちらが優先される。ここは無いときの基準版
      prettier # ai-orchestra の CI（facet-format）はこの版に合わせる
      ruff
      stylua
      # gotools を丸ごと入れると bundle が /usr/bin/bundle を隠すため goimports だけ出す
      (runCommand "goimports" { } ''
        mkdir -p $out/bin
        ln -s ${gotools}/bin/goimports $out/bin/goimports
      '')
      # Neovim が dotfiles 内の nix / sh / yaml / toml を保存時に整形する。
      # 対象・除外・オプションは treefmt.nix がそのまま効く
      (runCommand "dotfiles-treefmt" { } ''
        mkdir -p $out/bin
        ln -s ${treefmtWrapper}/bin/treefmt $out/bin/dotfiles-treefmt
      '')
      shfmt
      nixfmt
      shellcheck
      actionlint

      # --- その他 ---
      antigravity-cli # agy
      golangci-lint
      google-clasp
      # uv tool から移行。nixpkgs の mcp が 2.x になり mcp<2 の制約で落ちるため mcp_1 で組む。
      # 同じ修正が nixpkgs master に入っている（2026-10-25）。unstable に届いたら override を外す
      (mcp-proxy.override {
        python3Packages = python3Packages.overrideScope (final: prev: { mcp = final.mcp_1; });
      })
      sandbox-runtime # @anthropic-ai/sandbox-runtime
    ])
    ++ [
      # CodexBar で複数の Claude アカウントの利用状況を読む（docs/CLAUDE-SWAP.md）。
      (pkgs.callPackage ../../packages/claude-swap.nix { })

      # Zed の外部フォーマッタ用。ローカルの prettier を優先し、無ければ上の prettier を使う
      (pkgs.callPackage ../../packages/prettier-local-first.nix { })

      # 対話 zsh のレイテンシ計測（nixpkgs 未収録）
      (pkgs.callPackage ../../packages/zsh-bench.nix { })

      # Pencil 公式 CLI（pen / pencil）。.pen のヘッドレス編集に使う（nixpkgs 未収録）。
      # プロプライエタリのため改変・再配布しない前提で組んでいる（packages/pen-cli/default.nix）
      (pkgs.callPackage ../../packages/pen-cli { })

      # oh-my-pi（omp）。pi のフォーク（packages/omp/default.nix）
      (pkgs.callPackage ../../packages/omp { })

      # nixpkgs 未収録だが公式 flake あり
      taktPackage
    ];
}
