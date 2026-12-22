# Rex のタブ名をシェルから付ける。プロンプトではディレクトリ名、コマンドの実行中はコマンド名。
# Rex の「Prefer generated titles」を切って使う（config/rex の apply_appearance）。Rex の外では何もしない
[[ $TERM_PROGRAM == rex ]] || return 0

autoload -Uz add-zsh-hook

_rex_title() {
  printf '\e]2;%s\a' "$1"
}
_rex_title_precmd() {
  _rex_title "${(%):-%1~}"
}
# $2 は alias を展開した行（履歴が無効なら空なので $1 に戻す）。先頭の VAR=value は飛ばす
_rex_title_preexec() {
  local word
  for word in ${(z)${2:-$1}}; do
    [[ $word == *=* ]] && continue
    _rex_title "${word:t}"
    return
  done
}
add-zsh-hook precmd _rex_title_precmd
add-zsh-hook preexec _rex_title_preexec
