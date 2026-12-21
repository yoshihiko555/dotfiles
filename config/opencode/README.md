# OpenCode

## claude-mem で作業を記録する

OpenCode 2 は `~/.config/opencode/plugins/claude-mem.js` を自動で読み込む。
記録はこのプラグインが担当し、検索用の MCP は [opencode.json](opencode.json) の `mcp.servers.claude-mem` に定義する。
MacBook では Home Manager のリンクを通じて設定が反映される。リンク先の実体はこのリポジトリにある。

新しい MacBook では [pi と同じ手順](../../pi/README.md) で worker と配布物の版を確認する。
版が一致したら次のコマンドで配置し、OpenCode を再起動する。

```sh
root="$HOME/.claude/plugins/marketplaces/thedotmack"
mkdir -p "$HOME/.config/opencode/plugins" &&
  cp -n "$root/dist/opencode-plugin/index.js" "$HOME/.config/opencode/plugins/claude-mem.js"
```

pi と OpenCode の拡張はコピーのため、Claude Code 側の更新には追従しない。更新時は版と配置済みファイルを確認する。
短いセッションを実行後、次のコマンドで記録元ごとの件数と最終開始日時を確認できる。

```sh
sqlite3 -readonly ~/.claude-mem/claude-mem.db \
  'SELECT platform_source, count(*), max(started_at) FROM sdk_sessions GROUP BY 1'
```

## OpenCode から Pencil を使う

MacBook で Pen.app を開き、作業するリポジトリで `opencode` を起動する。Pencil の接続先や有効・無効を変えるときは、[opencode.json](opencode.json) の `mcp.pencil` を編集する。この設定では Pen.app 同梱の MCP サーバーを `--app desktop --agent openCodeCLI` で起動する。

Home Manager はこのファイルを `~/.config/opencode/opencode.json` にリンクする。リンクの作成後は dotfiles 側を編集すれば、次回の OpenCode 起動時に変更が読み込まれる。`task mcp-sync` は Claude Code と Codex 用の設定を同期する。[MacBook の配布設定](../nix/hosts/macbook/dotfiles.nix)・[共通 MCP の同期手順](../../shared/mcp/README.md)

## takt から OpenCode を使う

takt のステップを担当するモデルや MCP サーバーの割り当ては [takt/runtime.yaml](../../takt/runtime.yaml) で変更する。[プロバイダの割り当てと確認方法](../../takt/docs/providers.md)・[takt の権限と MCP](../../takt/docs/permissions-and-mcp.md)
