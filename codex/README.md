# Codex CLI

| アカウント | zsh での起動 | 設定・履歴の保存先（既定） |
|---|---|---|
| 個人用 | `cx` または `codex` | `~/.codex` |
| 会社用 | `cxw` | `~/.codex-work` |

会社用は専用の設定とログインを使う。初回の `task codex-work-init`、認証、スキルの同期は [会社アカウントの手順](../codex-work/README.md) を参照。

## 個人用 claude-mem

Claude Code 側の worker と `~/.local/bin/claude-mem` を使う。検索用プラグインの配布元は
`~/.claude/plugins/marketplaces/thedotmack`。登録は [config.toml](config.toml)、
記録用のフックは [hooks.json](hooks.json) にある。いずれも Home Manager のリンクで反映する。

新規端末でリンクを作成した後、プラグインのキャッシュがなければ一時領域で生成してコピーする。

```sh
tmp=$(mktemp -d) &&
  CODEX_HOME="$tmp" codex plugin marketplace add "$HOME/.claude/plugins/marketplaces/thedotmack" &&
  CODEX_HOME="$tmp" codex plugin add claude-mem@claude-mem-local &&
  mkdir -p "$HOME/.codex/plugins/cache" &&
  test ! -e "$HOME/.codex/plugins/cache/claude-mem-local" &&
  cp -R "$tmp/plugins/cache/claude-mem-local" "$HOME/.codex/plugins/cache/"
```

対話版の `/hooks` で claude-mem のコマンドを確認・承認し、新しい会話を開始する。
`codex exec` は未承認のフックを実行しない。検索が使えても自動記録は別途確認する。

## 個人用の設定を変えるとき

MacBook では Home Manager が個人用の設定ファイルやディレクトリを `~/.codex/` にリンクする。[MacBook のリンク設定](../config/nix/hosts/macbook/dotfiles.nix)

| 変更したいもの | 編集先・反映方法 |
|---|---|
| CLI の設定 | [config.toml](config.toml) を編集する |
| セッション開始時の hook | [hooks.json](hooks.json) に実行コマンドを登録する。herdr との連携処理は [herdr-agent-state.sh](herdr-agent-state.sh) にある |
| コマンドの実行ルール | [rules/default.rules](rules/default.rules) を編集する |
| エージェントへの指示 | [shared/agents/](../shared/agents/) の `core.md`（共通）、`dev.md`（開発）、`diff-codex.md`（Codex 固有）の該当箇所を編集し、dotfiles のルートで `task sync-agents` を実行する。生成した [AGENTS.md](AGENTS.md) は会社用でも共有する |
| 自作スキル | [shared/skills/](../shared/skills/) の `common/` または `codex-only/` で管理する。追加・削除時は `task sync-skills` で個人用のリンクを更新する |

## trust 登録の整理

trust は Codex がプロジェクトを開いて承認したときに設定へ書き込む。消えた worktree などの登録が溜まったら、dotfiles のルートで次を実行する。

```sh
task codex-trust-audit               # 登録されたパスの状態を確認
task codex-trust-prune               # 存在しないパスの削除候補を表示（変更なし）
task codex-trust-prune -- --apply    # 候補のプロジェクト設定をバックアップ付きで削除
```

- 既定で個人用（`codex/config.toml`）と会社用（`codex-work/config.toml`）の両方が対象。片方だけなら `TARGET=codex` / `TARGET=codex-work` を付ける。絞って確認したときは、`--apply` にも同じ `TARGET` を付ける（付けないと両方の候補を消す）。
- `prune` は実在するパスと symlink を残す。一時ディレクトリも存在していれば削除しない。
- パスそのものやファイルは削除せず、Codex 設定内の対応するプロジェクト項目だけを削除する。
- jq / taplo を使用し、対象外の設定が変わらないことを検証する。未対応の TOML 表記は書き込み前に停止する。
- バックアップは `~/.local/state/dotfiles/trust-backups/` に保存する。`TRUST_BACKUP_DIR` で変更できる。
  復旧時は表示された `.before` を設定の実体へ戻す（その後の変更まで戻るので事前に差分を確認する）。

## 関連手順

- 共通ルールやスキルの配布先を確認する。[共通設定の管理](../shared/README.md)
- 個人用の MCP サーバーやプラグインの登録・同期を行う。[MCP の手順](../shared/mcp/README.md)・[プラグインの手順](../shared/plugins/README.md)
