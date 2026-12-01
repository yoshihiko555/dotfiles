# Codex CLI

| アカウント | zsh での起動 | 設定・履歴の保存先（既定） |
|---|---|---|
| 個人用 | `cx` または `codex` | `~/.codex` |
| 会社用 | `cxw` | `~/.codex-work` |

会社用は専用の設定とログインを使う。初回の `task codex-work-init`、認証、スキルの同期は [会社アカウントの手順](../codex-work/README.md) を参照。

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
- 手で追加・削除するときは `scripts/codex-trust-manage.sh add|rm [path]` を使う（既定は個人用。会社用は `CODEX_CONFIG_PATH` で指定）。

## 関連手順

- 共通ルールやスキルの配布先を確認する。[共通設定の管理](../shared/README.md)
- 個人用の MCP サーバーやプラグインの登録・同期を行う。[MCP の手順](../shared/mcp/README.md)・[プラグインの手順](../shared/plugins/README.md)
