#!/usr/bin/env bash
# task（引数なし）の分類つき一覧が、見出しの順・取りこぼし・色の有無を守るか確認する。
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
work=$(mktemp -d "${TMPDIR:-/tmp}/test-task-list.XXXXXX")
trap 'rm -rf "$work"' EXIT

repo="$work/repo with spaces"
mkdir -p "$repo/taskfiles"
cat >"$repo/Taskfile.yml" <<'EOF'
version: "3"
includes:
  second:
    taskfile: ./taskfiles/second.yml
    flatten: true
  first:
    taskfile: ./taskfiles/first.yml
    flatten: true
  plain:
    taskfile: ./taskfiles/plain.yml
    flatten: true
tasks:
  default:
    desc: 一覧
    silent: true
    cmds:
      - bash "{{.ROOT_DIR}}/task-list.sh" "{{.ROOT_DIR}}"
  root-task:
    desc: ルートのタスク
    cmds: [echo root]
EOF
printf '%s\n' '# 一覧の見出し: 後に定義した見出し' 'version: "3"' 'tasks:' \
  '  zeta:' '    desc: Z の説明' '    cmds: [echo z]' \
  '  alpha:' '    desc: A の説明' '    cmds: [echo a]' >"$repo/taskfiles/second.yml"
printf '%s\n' '# 一覧の見出し: 先に定義した見出し' 'version: "3"' 'tasks:' \
  '  middle:' '    desc: M の説明' '    cmds: [echo m]' \
  '  hidden:' '    cmds: [echo h]' >"$repo/taskfiles/first.yml"
printf '%s\n' 'version: "3"' 'tasks:' \
  '  plain-task:' '    desc: 見出しなし' '    cmds: [echo p]' >"$repo/taskfiles/plain.yml"
cp "$ROOT/scripts/task-list.sh" "$repo/task-list.sh"

task --dir "$repo" >"$work/output"
expected="後に定義した見出し
  alpha       A の説明
  zeta        Z の説明

先に定義した見出し
  middle      M の説明

その他
  plain-task  見出しなし
  root-task   ルートのタスク"
diff <(printf '%s\n' "$expected") "$work/output"
if grep -q $'\e' "$work/output"; then exit 1; fi
echo '成功: includes の順の見出し・見出し内の名前順・見出しなしと root は「その他」・desc なしは出さない・端末以外は色なし'

task --dir "$ROOT" >"$work/real"
shown=$(grep -c '^  ' "$work/real")
listed=$(task --dir "$ROOT" --list --json | jq '[.tasks[] | select(.name != "default")] | length')
[[ "$shown" == "$listed" ]]
if grep -qx 'その他' "$work/real"; then exit 1; fi
echo "成功: 実際の Taskfile で ${listed} 件をすべて表示し、見出しなしのタスクが無い"
