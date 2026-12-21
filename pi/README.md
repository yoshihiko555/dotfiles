# pi

MacBook では作業したいリポジトリで `pi` を起動する。ユーザー設定の配置先は `~/.pi/agent/`。拡張本体とその権限ルール（`config/gate.json`）は [pi-harness](https://github.com/yoshihiko555/pi-harness) で管理する。

## claude-mem で作業を記録する

MacBook では Claude Code と同じ worker を使う。pi 1.10.0 と claude-mem 17.16.1 で記録と要約を確認した。
検索は拡張の `mem_search` → `mem_timeline` → `mem_get_observations` を使う。MCP の追加登録は不要。
pi-harness が未分類のツールに確認を求める場合、対話モードで内容を確認する。`pi -p` では確認できず検索が止まる。

新しい MacBook では、次の2つの版が一致することを確認してから、配布物を空の拡張ディレクトリに配置する。
既存の拡張は上書きしない。配置後は pi を再起動する。

```sh
root="$HOME/.claude/plugins/marketplaces/thedotmack"
curl -fsS http://localhost:37777/api/version
jq -r .version "$root/package.json"
```

```sh
dest="$HOME/.pi/agent/extensions/claude-mem"
mkdir -p "$HOME/.pi/agent/extensions" &&
  mkdir "$dest" &&
  cp "$root"/dist/pi-extension/{index.js,*.txt,TYPEBOX-PROVENANCE.json} "$dest/" &&
  printf '%s\n' '{"name":"@claude-mem/pi","private":true,"type":"module"}' > "$dest/package.json"
```

## 設定の編集先

| 変えたいもの | dotfiles の編集先 | 反映方法 |
|---|---|---|
| 既定のプロバイダ・モデル、表示設定、拡張パッケージの登録 | [settings.json](settings.json) | 下記の手順で実機へコピー |
| 利用できるプロバイダ・モデルの定義 | [models.json](models.json) | Home Manager のリンク経由で pi が読む |
| MCP サーバー | [mcp.json](mcp.json) | 同じくリンク経由。`/mcp` で保存した変更もこのファイルに入る |
| エージェントへの指示 | [共通・開発用の指示](../shared/agents/) と [pi 固有の指示](../shared/agents/diff-pi.md) | `task sync-agents` で [AGENTS.md](AGENTS.md) を生成 |
| スキル | [共通スキル](../shared/skills/common/)・[pi 専用スキル](../shared/skills/pi-only/) | `task sync-skills` で [skills/](skills/) のリンクを更新 |

## settings.json の反映と回収

dotfiles のルートで、変更した側に応じて実行する。

| 操作 | コマンド |
|---|---|
| dotfiles で編集した設定を実機に反映する | `task apply-settings TARGET=pi` |
| pi の `/model` などで変更した設定を dotfiles に取り込む | `task adopt-settings TARGET=pi` |
| 実機に未回収の変更があるか確認する | `task status` の `pi settings` 欄を見る |

Nix の switch でも設定が反映される。実機側に未回収の変更があると上書きを見送る。両側を編集した場合は、回収前に差分を確認する。`deviceId` と `lastChangelogVersion` は回収時に除かれ、反映時には端末側の値が引き継がれる。[MacBook の配布設定](../config/nix/hosts/macbook/dotfiles.nix)

## 設計の経緯

- [設定を dotfiles、拡張を pi-harness に置く理由（ADR-0007）](../docs/adr/ADR-20261013-0007-pi-harness-separate-repo.md)
- [settings.json を実ファイルとして配り、端末固有の値を除く理由（ADR-0008）](../docs/adr/ADR-20261026-0008-pi-settings-mutable-copy.md)
