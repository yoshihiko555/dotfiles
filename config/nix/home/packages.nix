{ pkgs, ... }:
{
  # 3 台共通の CLI パッケージ。
  # 方針（ROADMAP「既存ツールとの共存方針」）に従い、nixpkgs 収録の CLI は
  # brew ではなく Nix で管理する（2026-08-01 に homebrew.brews から移行）。
  # brew に残るのは nixpkgs 未収録のもの（git-gtr 等）と cask、および
  # Hermes Agent の LLM 基盤（llama.cpp / llama-swap / miniserve。
  # 絶対パス参照の調査が済むまで brew 残留、hosts/hermes 参照）。
  # 言語ランタイムは mise の担当（mise 本体はここで導入する）。
  home.packages = with pkgs; [
    ccusage # shell/zsh/ccusage.zsh の ccu が使う
    d2
    delta # 共有の Git 設定で差分のページャに使う
    fd
    fzf
    gh
    ghq
    git
    glow
    lazygit
    mise
    neovim
    ripgrep
    starship
    tmux
    tree
    tree-sitter # nvim-treesitter（main branch）の grammar ビルドに必須。brew の tree-sitter-cli 相当
    yazi
    zoxide

    # --- LSP（ADR-20260925-0005）---
    # Neovim と Claude Code の LSP プラグインが PATH から使う。
    # typescript は typescript-language-server が内部で参照するため別に入れない
    gopls
    lua-language-server
    marksman # Markdown
    nixd
    pyright
    typescript-language-server
    vscode-langservers-extracted # JSON（vscode-json-language-server）
    yaml-language-server
  ];
}
