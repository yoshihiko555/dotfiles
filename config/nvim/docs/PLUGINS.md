# プラグイン一覧

導入済みプラグインの一覧。なぜ入れたのか・何をしているのかを記録する。

## Phase 1: 見た目 & ナビゲーション

| プラグイン | 設定ファイル | 用途 | 導入理由 |
|-----------|-------------|------|---------|
| [tokyonight.nvim](https://github.com/folke/tokyonight.nvim) | `plugins/colorscheme.lua` | カラースキーム（moon テーマ） | 端末（Ghostty / WezTerm）と統一した配色でモチベーション維持 |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | `plugins/treesitter.lua` | 構文解析ベースのハイライト・インデント | 正規表現ベースより正確なシンタックスハイライトを実現 |
| [fzf-lua](https://github.com/ibhagwan/fzf-lua) | `plugins/fzf-lua.lua` | ファジーファインダー（ファイル検索・grep・LSP連携） | 素早いファイル移動・コード検索で編集効率を確保 |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | `plugins/lualine.lua` | ステータスライン・上部のバッファ / タブ一覧 | モード・ブランチ・ファイル情報と、開いているバッファ・タブを常時表示 |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | `plugins/which-key.lua` | キーマップのリアルタイム表示 | Vim キーバインドの学習補助 |
| [neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim) | `plugins/neo-tree.lua` | ファイルエクスプローラー | VSCode のサイドバーに相当するファイルツリー |
| [yazi.nvim](https://github.com/mikavilpas/yazi.nvim) | `plugins/yazi.lua` | Yazi でファイルを操作 | `<leader>-` で編集中のファイルの場所を開ける |
| [oil.nvim](https://github.com/stevearc/oil.nvim) | `plugins/oil.lua` | ディレクトリをバッファとして編集（試用中） | `-` で開き、行の書き換えと `:w` で名前変更・削除・作成・移動をする。消したファイルはごみ箱へ。ディレクトリを開いたときの表示は neo-tree のまま |
| [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | — （依存として自動導入） | ファイルアイコン表示 | lualine / neo-tree / alpha 等のアイコン表示に必要 |
| [alpha-nvim](https://github.com/goolord/alpha-nvim) | `plugins/alpha.lua` | 起動画面（ダッシュボード） | よく使う操作への素早いアクセスと見た目の演出 |

## Phase 2: 編集効率

| プラグイン | 設定ファイル | 用途 | 導入理由 |
|-----------|-------------|------|---------|
| [nvim-cmp](https://github.com/hrsh7th/nvim-cmp) | `plugins/cmp.lua` | 補完エンジン | 入力中に自動で補完候補をポップアップ表示する。VSCode の補完体験に相当 |
| [cmp-nvim-lsp](https://github.com/hrsh7th/cmp-nvim-lsp) | `plugins/cmp.lua`（依存） | LSP 補完ソース | LSP サーバーの補完候補を nvim-cmp に渡す橋渡し |
| [cmp-buffer](https://github.com/hrsh7th/cmp-buffer) | `plugins/cmp.lua`（依存） | バッファ補完ソース | 現在開いているファイル内の単語を補完候補に追加 |
| [cmp-path](https://github.com/hrsh7th/cmp-path) | `plugins/cmp.lua`（依存） | パス補完ソース | ファイルパスの入力を補完 |
| [cmp-cmdline](https://github.com/hrsh7th/cmp-cmdline) | `plugins/cmp.lua`（依存） | コマンドライン補完ソース | `:` `/` `?` のコマンドライン入力を補完 |
| [LuaSnip](https://github.com/L3MON4D3/LuaSnip) | `plugins/cmp.lua`（依存） | スニペットエンジン | スニペットの展開・Tab でのジャンプを担当。nvim-cmp に必須 |
| [friendly-snippets](https://github.com/rafamadriz/friendly-snippets) | `plugins/cmp.lua`（依存） | 汎用スニペット集 | 各言語の定型コード（if, for, func 等）を即座に展開 |
| [cmp_luasnip](https://github.com/saadparwaiz1/cmp_luasnip) | `plugins/cmp.lua`（依存） | LuaSnip 補完ソース | LuaSnip のスニペットを nvim-cmp の補完候補に表示 |
| [nvim-autopairs](https://github.com/windwp/nvim-autopairs) | `plugins/autopairs.lua` | 括弧・引用符の自動ペア | `(` `"` `{` 等の入力時に自動で閉じる。nvim-cmp と連携し補完確定時もペアを閉じる |
| [nvim-surround](https://github.com/kylechui/nvim-surround) | `plugins/surround.lua` | 囲み文字の操作（ys / ds / cs） | 括弧・引用符・タグの追加・変更・削除を素早く行う |
| [indent-blankline.nvim](https://github.com/lukas-reineke/indent-blankline.nvim) | `plugins/indent-blankline.lua` | インデントガイド表示 | インデントの縦線でネスト構造を可視化。現在スコープを水色で強調 |

## Phase 3: Git連携

| プラグイン | 設定ファイル | 用途 | 導入理由 |
|-----------|-------------|------|---------|
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | `plugins/gitsigns.lua` | ガターサイン・hunk操作・inline blame・word diff | エディタ内でリアルタイムにGit差分を確認。hunk単位のステージ/リセットで細かいコミット操作が可能 |
| [codediff.nvim](https://github.com/esmuellert/codediff.nvim) | `plugins/codediff.lua` | VSCode風diff viewer（サイドバイサイド・文字レベルハイライト） | PR前のdiff確認やファイル履歴の確認をNeovim内で完結。lazygitと役割分担 |

## Phase 4: LSP強化 & コード品質

| プラグイン | 設定ファイル | 用途 | 導入理由 |
|-----------|-------------|------|---------|
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | `plugins/lsp.lua` | 各LSPサーバーの設定テンプレート | `vim.lsp.config()` によるサーバー固有設定の簡略化。gopls / pyright / ts_ls / lua_ls / nixd と、文書・設定ファイル向けの marksman / jsonls / yamlls / taplo を `vim.lsp.enable` で起動。サーバー本体は Nix で導入（ADR-20260925-0005、taplo は MacBook のみ）。文書・設定ファイル向けは保存時に整形しない（整形は conform） |
| [SchemaStore.nvim](https://github.com/b0o/SchemaStore.nvim) | `plugins/lsp.lua`（依存） | JSON / YAML のスキーマ集 | jsonls / yamlls に渡し、GitHub Actions・compose・`.claude/settings.json` などを検査・補完する（ファイルの場所で判定するため、dotfiles の `claude/settings.json` は対象外） |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | `plugins/conform.lua` | フォーマッタ統合（保存時自動フォーマット） | 言語ごとのフォーマッタを統一管理。dotfiles 内の nix / sh / yaml / toml は treefmt（`dotfiles-treefmt`）経由。LSPフォーマットへのフォールバック付き |
| [nvim-lint](https://github.com/mfussenegger/nvim-lint) | `plugins/lint.lua` | リンター統合 | 保存時・読込時・挿入離脱時にリンターを実行し診断を表示。Go: golangci-lint, TS/JS: プロジェクトのローカル eslint（設定があるときのみ）, Python: ruff, sh/bash: shellcheck, zsh: `zsh -n`, GitHub Actions: actionlint |
| [trouble.nvim](https://github.com/folke/trouble.nvim) | `plugins/trouble.lua` | 診断・シンボル・LSP参照の一覧表示 | quickfixより見やすいUIで診断一覧を表示。ワークスペース/バッファ単位の切り替えが可能 |
| [lazydev.nvim](https://github.com/folke/lazydev.nvim) | `plugins/lazydev.lua` | Neovim Lua API の型定義補完 | lua_ls に vim.* API の型情報を提供し、誤検知（undefined field 等）を解消 |
| [todo-comments.nvim](https://github.com/folke/todo-comments.nvim) | `plugins/todo-comments.lua` | TODO/FIXME/HACK等の強調・検索 | コード内のTODOコメントをハイライト表示し、fzf-luaで横断検索が可能 |

## Phase 5: デバッグ & テスト（Go / Python / TypeScript）

| プラグイン | 設定ファイル | 用途 | 導入理由 |
|-----------|-------------|------|---------|
| [nvim-dap](https://github.com/mfussenegger/nvim-dap) | `plugins/dap.lua`（依存） | ブレークポイント・ステップ実行・REPL | 言語共通の DAP 操作を `<leader>d` に集約 |
| [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui) | `plugins/dap.lua` | 変数・スタック・監視式・ブレークポイントの表示 | セッション開始・終了に合わせた UI と手動切り替え |
| [nvim-nio](https://github.com/nvim-neotest/nvim-nio) | `plugins/dap.lua`（依存） | 非同期処理 | dap-ui の必須依存。neotest 本体は導入しない |
| [nvim-dap-go](https://github.com/leoluz/nvim-dap-go) | `plugins/dap-go.lua` | Delve 起動・Go 実行・テストの構成 | 既存アダプターと Treesitter による付近のテスト検出を利用 |
| [nvim-dap-python](https://github.com/mfussenegger/nvim-dap-python) | `plugins/dap-python.lua` | debugpy 起動・Python 実行の構成 | venv の自動検出と `.env` の読み込みを利用 |

Delve・debugpy・js-debug の実行ファイルは MacBook の Nix `hosts/macbook/packages.nix`、
Go / Python / Node は mise で管理する。TypeScript / JavaScript は専用プラグインを使わず、`plugins/dap-js.lua` で
js-debug へ直接つなぐ。言語ごとの登録は各 `dap-<言語>.lua` から `dap.lua` の `opts` に追加する（ADR-20260929-0014）。
共通キーで dap-ui と依存を読み込み、Go / Python バッファでは言語プラグインが UI 初期化後に構成を登録する。
別の言語のバッファで launch.json の構成を実行したときも、その時点で言語プラグインを読み込む。
導入・操作・実機検証の状況は [デバッグガイド](cheatsheet/debugging.md) を参照。

## herdr / tmux 連携

| プラグイン | 設定ファイル | 用途 | 導入理由 |
|-----------|-------------|------|---------|
| [smart-splits.nvim](https://github.com/smart-splits-nvim/smart-splits.nvim) | `plugins/smart-splits.lua` | Neovim ↔ herdr / tmux のシームレスなペイン移動・リサイズ | Alt+h/j/k/l で境界を意識せずペイン移動。Alt+Shift+H/J/K/L でリサイズ。v3 はマルチプレクサ連携が別プラグインに分かれたため v2 に固定 |

## AI 補完

| プラグイン | 設定ファイル | 用途 | 導入理由 |
|-----------|-------------|------|---------|
| [copilot.lua](https://github.com/zbirenbaum/copilot.lua) | `plugins/copilot.lua` | GitHub Copilot によるインライン補完 | AI による入力補完でコーディング速度を向上。Ctrl+y で accept、Ctrl+e で dismiss |

## Markdown・画像表示

| プラグイン | 設定ファイル | 用途 | 導入理由 |
|-----------|-------------|------|---------|
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | `plugins/render-markdown.lua` | Markdown のエディタ内プレビュー | 見出し・リスト等をエディタ内で装飾表示 |
| [mermaid-nvim](https://github.com/searleser97/mermaid-nvim) | `plugins/mermaid.lua` | Mermaid 図を文字で描画 | Markdown バッファ内で図を読み、`<leader>mf` で拡大できる |
| [snacks.nvim](https://github.com/folke/snacks.nvim) | `plugins/snacks.lua` | herdr 内で画像を表示 | 編集中に画像ファイルや Markdown の画像リンクを確認できる |

## コア設定（プラグイン外）

| ファイル | 用途 |
|---------|------|
| `init.lua` | lazy.nvim の起動と、0.12 組み込みの ui2（長いメッセージで「Press ENTER」の待ちを出さない、試験段階） |
| `core/keymaps.lua` | 一般キーマップ（バッファ・タブ操作・quickfix、0.12 組み込みの Undo 履歴 `<leader>uu`） |
| `core/options.lua` | Neovim 基本オプション（行番号・インデント・検索等） |

コメント操作（`gcc` / `gc`）は Neovim 組み込みを使い、プラグインは入れていない。
