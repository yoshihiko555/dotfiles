#!/usr/bin/env bash
# _help_print が端末へ出すときだけ色を付け、パイプと NO_COLOR では本文を変えないことを確認する。
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ZSH_BIN="$(command -v zsh)"
work=$(mktemp -d "${TMPDIR:-/tmp}/test-help-print.XXXXXX")
trap 'rm -rf "$work"' EXIT

cat >"$work/in" <<'HELP'
Usage:
  wt rm <branch...> [options...]
  wt rm               # fzf で選んで削除

── オプション ──────────
  -b, --breakdown     モデル別の金額
  片方だけにあるもの  説明だけの行
HELP

# 擬似端末の上で実行する（script の引数は macOS と Linux で違う）。
# macOS の script は標準入力の終わりを ^D と後退文字で端末に映すので取り除く。
run_tty() {
  local cmd='source "$DOTFILES/shell/zsh/help.zsh"; _help_print <"$IN"'
  if [[ "$(uname)" == Darwin ]]; then
    DOTFILES="$ROOT" IN="$work/in" script -q /dev/null "$ZSH_BIN" -f -c "$cmd" </dev/null
  else
    DOTFILES="$ROOT" IN="$work/in" script -qc "$ZSH_BIN -f -c '$cmd'" /dev/null </dev/null
  fi | tr -d '\r\b' | sed '1s/^\^D//'
}

DOTFILES="$ROOT" "$ZSH_BIN" -f -c 'source "$DOTFILES/shell/zsh/help.zsh"; _help_print' <"$work/in" >"$work/pipe"
diff -u "$work/in" "$work/pipe"
echo '成功: パイプへは本文をそのまま出す'

NO_COLOR=1 run_tty >"$work/nocolor"
diff -u "$work/in" "$work/nocolor"
echo '成功: NO_COLOR では端末でも本文をそのまま出す'

run_tty >"$work/tty"
esc=$'\e'
diff -u - "$work/tty" <<HELP
${esc}[1;32mUsage:${esc}[0m
  ${esc}[33mwt${esc}[0m rm ${esc}[35m<branch...>${esc}[0m ${esc}[35m[options...]${esc}[0m
  ${esc}[33mwt${esc}[0m rm               ${esc}[2m# fzf で選んで削除${esc}[0m

${esc}[1;32m── オプション ──────────${esc}[0m
  ${esc}[36m-b${esc}[0m, ${esc}[36m--breakdown${esc}[0m     モデル別の金額
  片方だけにあるもの  説明だけの行
HELP
echo '成功: 端末へは見出し・コマンド・オプション・引数・コメントに色を付ける'

sed "s/${esc}\[[0-9;]*m//g" "$work/tty" | diff -u "$work/in" -
echo '成功: 色を外すと元の本文と一致する'
