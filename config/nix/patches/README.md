# Nix パッチ

このディレクトリの `*.patch` は上流未修正の問題に対する暫定修正。
上流で解決したら該当の override とパッチを取り除く。

---

## takt list の削除で squash merge 済みのブランチが残る問題

`takt-list-delete-squashed-branch.patch` は takt 0.75.0 向けの暫定修正（0.82.0 でもそのまま当たる。上流は未修正）。
`hosts/macbook/packages.nix` の `taktPackage` で `postInstall` から適用する。
ビルド済みの `dist/*.js` を対象にするため `patches =` ではなく `postInstall` で当てる。

### 症状

`takt list` でタスクを削除すると `Could not delete branch takt/... You may delete it manually.` が出て、
タスクは消えるがローカルの `takt/*` ブランチが残る。

worktree 型タスクのブランチは `git branch -d` で消している。
GitHub で squash merge すると元のコミットは main に含まれないため、`-d` が拒否する。
Web UI（`takt ui`）の削除は同じ場面で `-D` を使っており、CLI だけが残る。

### 修正内容

`deleteBranch` の worktree 分岐で、`requireCleanupSuccess` が付いていない呼び出しだけ `-D` にする。
付いていないのは人が実行する `takt list`（対話・`--action delete`）で、削除前に確認がある。
付いているのは manager が MCP でゴールのタスクを外す経路で、今までどおり `-d` のまま。
`mergeBranch` の `-d`（マージ後の片付け）は変えない。

### 対象外

- goal ブランチ（`takt/<日時>-goal-<id>`）は takt のどの削除経路でも消えない。
  PR のマージ後に `git branch -D` で消す。GitHub 側はリポジトリ設定の `deleteBranchOnMerge` で消える。

### 更新・撤回

`nxu takt` で takt を上げたら、`dist/features/tasks/list/taskBranchLifecycleActions.js` が変わっていないかを確認する。
変わっていればパッチが当たらず、ビルドが落ちる。
上流には [nrslib/takt#2316](https://github.com/nrslib/takt/issues/2316) で報告済み（2026-12-23）。
上流で squash merge 済みのブランチも消せるようになったら、パッチと `packages.nix` の該当行を取り除く。

---

## takt の daemon が symlink の config.yaml で読めない問題（2026-12-01 撤去）

`takt-daemon-config-symlink.patch` は takt 0.75.0 向けの暫定修正だった。
daemon（`takt manager` の常駐プロセス）が `~/.takt/config.yaml` を `O_NOFOLLOW` で開くため、
home-manager の symlink だと `ELOOP` で起動できなかった。

takt 0.78.0 で、daemon が symlink の設定ファイルを辿って読むようになった（上流 #2100）。
同じ版で `dist/features/daemon/configuration.js` が書き換わりパッチが当たらなくなったため、
パッチと `taktPackage` の該当行を取り除いた。

再発した場合は `~/.takt/logs/daemon-start-*.log` に `ELOOP` が出ていないかを確認する。

---

## tmux の同期描画修正（2026-10-26 撤去）

`tmux-sync-clear.patch` は tmux 3.7c 向けの暫定修正だった。
takt / Ink が同期描画（DECSET 2026）の中で全画面消去を行うと、
tmux が本文の描画前に空画面を端末へ確定し、画面が点滅していた。

tmux 3.8 で、同期中は端末への描画を保留して同期終了時に再描画する処理が上流に入った
（`screen-write.c` の `screen_write_should_draw_lines`）。
nixpkgs の 3.8 更新に合わせて、パッチと `home/packages.nix` の override を取り除いた。

点滅が再発した場合の調査記録: https://app.notion.com/p/3d26d81aac5281028876f0d6de84e2fd

### tmux を更新・差し替えるとき

1. `task nix-fmt` で整形し、`nxbd` で MacBook のビルドと世代差分を確認する。
2. ビルドした tmux を別ソケットで起動し、takt の長い会話・推論・ツール実行と、
   日本語表示・スクロールを確認する。既存サーバーにテスト入力を送らない。
   エージェントによる検証は仮想端末内で行い、ユーザーのタブ・ウィンドウ・
   フォーカスを変更しない。表示の複製や確認用GUIタブも勝手に開かない。
3. 検証後に `nxs` でインストールする。
4. 既存セッションの作業終了後に、普段の tmux サーバーを新しい版で起動し直す。
   インストールや設定再読み込みだけでは、起動済みサーバーのコードは変わらない。
   作業中の既定サーバーに `kill-server` を実行しない。
   再起動後の `default` は通常の WezTerm 起動処理に作成させる。
   `tmux new-session -s default` だけで先に作ると baton が起動しない。
   WezTerm の `new-session -A` は既存セッションへ接続するだけなので、
   その状態で WezTerm を開き直しても baton は起動しない。
   空の `default` を作ってしまった場合は、そのシェルで `baton` を実行する。
