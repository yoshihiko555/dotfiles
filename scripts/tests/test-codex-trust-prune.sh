#!/usr/bin/env bash
# 実設定には触れず、prune の候補判定と削除範囲を確認する。
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
work=$(mktemp -d "${TMPDIR:-/tmp}/test-trust-prune.XXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir "$work/exists"
ln -s "$work/absent-target" "$work/broken-link"
printf '%s\n' '# 保持するコメント' 'model = "unchanged"' \
  "[projects.\"$work/exists\"]" 'trust_level = "trusted"' 'extra = "keep"' \
  "[projects.\"$work/missing\"]" 'trust_level = "trusted"' \
  "[projects.\"$work/missing\".options]" 'extra = "remove"' \
  "[projects.\"$work/missing-untrusted\"]" 'trust_level = "untrusted"' \
  "[projects.\"$work/broken-link\"]" 'trust_level = "trusted"' \
  '[mcp_servers.example]' 'url = "https://example.test/mcp"' >"$work/config.toml"
ln -s "$work/config.toml" "$work/link.toml"
printf '%s\n' "[projects.\"$work/exists\"]" 'trust_level = "trusted"' \
  "[projects.\"$work/missing-work\"]" 'trust_level = "trusted"' >"$work/work.toml"

# task の入口は一時 repo に写して呼ぶ（実 repo の設定に --apply しない）。
repo="$work/repo with spaces"
mkdir -p "$repo/scripts" "$repo/taskfiles" "$repo/codex" "$repo/codex-work"
cp "$ROOT"/scripts/codex-trust-prune.sh "$ROOT"/scripts/codex-trust-audit.py "$repo/scripts/"
cp "$ROOT/taskfiles/util.yml" "$repo/taskfiles/"
printf '%s\n' 'version: "3"' 'includes:' '  util:' '    taskfile: ./taskfiles/util.yml' '    flatten: true' >"$repo/Taskfile.yml"
ln -s "$work/link.toml" "$repo/codex/config.toml"
ln -s "$work/work.toml" "$repo/codex-work/config.toml"
# task は環境変数ではなく TARGET で対象を決める。
export CODEX_CONFIG_PATH="$work/not-used.toml"
export TRUST_BACKUP_DIR="$work/backups"
cp "$work/config.toml" "$work/before"
cp "$work/work.toml" "$work/work-before"

task --dir "$repo" codex-trust-prune >"$work/output"
cmp "$work/config.toml" "$work/before"
cmp "$work/work.toml" "$work/work-before"
grep -q '2 件' "$work/output"
grep -q '1 件' "$work/output"
task --dir "$repo" codex-trust-prune TARGET=codex-work >"$work/output"
grep -q '1 件' "$work/output"
if grep -q '2 件' "$work/output"; then exit 1; fi
if task --dir "$repo" codex-trust-prune TARGET=unknown >"$work/output" 2>&1; then exit 1; fi
task --dir "$repo" codex-trust-audit >"$work/output"
grep -q "^config: .*/repo with spaces/codex/config.toml$" "$work/output"
grep -q "^config: .*/repo with spaces/codex-work/config.toml$" "$work/output"
echo '成功: task の候補表示・TARGET での絞り込み・不正な TARGET の拒否・audit の両設定表示'

task --dir "$repo" codex-trust-prune TARGET=codex -- --apply >"$work/output"
[[ -L "$work/link.toml" && -L "$repo/codex/config.toml" ]]
cmp "$work/work.toml" "$work/work-before"
"${TAPLO_BIN:-taplo}" get -f "$work/config.toml" -o json | jq -e --arg root "$work" '
  .model == "unchanged" and .mcp_servers.example.url == "https://example.test/mcp" and
  (.projects | keys | length == 2) and .projects[$root + "/exists"].extra == "keep" and
  .projects[$root + "/broken-link"].trust_level == "trusted"
' >/dev/null
for backup in "$work"/backups/*.before; do cmp "$backup" "$work/before"; done
cp "$work/config.toml" "$work/after"
CODEX_CONFIG_PATH="$work/link.toml" bash "$ROOT/scripts/codex-trust-manage.sh" prune --apply >"$work/output"
cmp "$work/config.toml" "$work/after"
echo '成功: task からの削除・missing のみ削除・設定/リンク保持・対象外の設定は不変・バックアップ・冪等性'

printf '%s\n' 'broken = [' >"$work/config.toml"
cp "$work/config.toml" "$work/invalid"
if CODEX_CONFIG_PATH="$work/link.toml" bash "$ROOT/scripts/codex-trust-manage.sh" prune --apply >"$work/output" 2>&1; then exit 1; fi
cmp "$work/config.toml" "$work/invalid"
echo '成功: 不正な TOML は変更せず停止'

if task --dir "$repo" codex-trust-prune >"$work/output" 2>&1; then exit 1; fi
grep -q '^== codex-work/config.toml ==$' "$work/output"
echo '成功: 片方の設定が壊れていても残りを処理し、非 0 で終わる'
