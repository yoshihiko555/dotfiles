#!/usr/bin/env bash
# task（引数なし）で、タスクを taskfiles/ の見出しごとにまとめて一覧する。
# 見出しは各ファイル先頭の「# 一覧の見出し:」、見出しの順は Taskfile.yml の includes の順。
# 見出しが無いファイルや includes 外のタスクは「その他」にまとめる。
set -euo pipefail
root="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

bold="" green="" reset=""
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  bold=$'\e[1m' green=$'\e[32m' reset=$'\e[0m'
fi

files=$(
  grep -oE 'taskfiles/[A-Za-z0-9_.-]+\.ya?ml' "$root/Taskfile.yml" | while IFS= read -r rel; do
    label=$(sed -n 's/^# 一覧の見出し: *//p' "$root/$rel" 2>/dev/null | head -n 1)
    jq -n --arg rel "$rel" --arg label "${label:-その他}" '{rel: $rel, label: $label}'
  done | jq -s .
)

task --dir "$root" --list --json | jq -r --argjson files "$files" '
  def label_of($path):
    ([$files[] | . as $f | select($path | endswith("/" + $f.rel)) | $f.label] | first) // "その他";
  ([$files[].label] + ["その他"] | reduce .[] as $l ([]; if any(.[]; . == $l) then . else . + [$l] end)) as $order
  | [.tasks[] | select(.name != "default") | {label: label_of(.location.taskfile), name, desc}] as $tasks
  | $order[] as $l
  | ($tasks | map(select(.label == $l)) | sort_by(.name)) as $group
  | select($group | length > 0)
  | "#\t\($l)", ($group[] | "\(.name)\t\(.desc)")
' | awk -F'\t' -v bold="$bold" -v green="$green" -v reset="$reset" '
  { kind[NR] = $1; text[NR] = $2; if ($1 != "#" && length($1) > width) width = length($1) }
  END {
    for (i = 1; i <= NR; i++) {
      if (kind[i] == "#") {
        if (i > 1) print ""
        print bold text[i] reset
      } else {
        printf ("  %s%-" width "s%s  %s\n"), green, kind[i], reset, text[i]
      }
    }
  }
'
