#!/usr/bin/env python3
"""claude/hooks/skill-cheatsheet.py を、仮のスキル一式と偽の claude で確認する。"""

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest


SCRIPT = Path(__file__).resolve().parents[2] / "claude/hooks/skill-cheatsheet.py"

SHEET = """\
# 表

## 調べたい

- まず `/pstack:how`。古いなら `/pstack:old`。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 仕組みを知りたい | `/pstack:how` |  | 手書きの補足 |
| 昔のもの | `/pstack:old` |  |  |

## 作りたい

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 仕様から作りたい | `/mattpocock-skills:implement` | ○ | `/pstack:how` の後 |
| コミットしたい | `/commit` | ○ |  |
"""

FAKE_CLAUDE = """\
#!/bin/sh
echo call >> "$HOME/calls"
cat > "$HOME/input.json"
cat "$HOME/reply.json"
"""


class SkillCheatsheetTests(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.home = Path(work.name).resolve()
        self.repo = self.home / "repo"
        self.script = self.repo / "claude/hooks/skill-cheatsheet.py"
        self.script.parent.mkdir(parents=True)
        shutil.copy(SCRIPT, self.script)
        self.sheet = self.repo / "claude/docs/CHEATSHEET.md"
        self.lock = self.repo / "claude/docs/CHEATSHEET.lock.json"
        self.sheet.parent.mkdir()
        self.sheet.write_text(SHEET)

        self.pstack = self.home / "cache/pstack"
        self.matt = self.home / "cache/matt"
        self.skill(self.repo / "claude/skills/commit", auto=True)
        self.skill(self.pstack / "skills/how")
        self.skill(self.pstack / "skills/old")
        self.skill(self.matt / "skills/eng/implement", auto=True)
        self.skill(self.matt / "skills/beta/draft", auto=True)
        manifest = self.matt / ".claude-plugin/plugin.json"
        manifest.parent.mkdir()
        manifest.write_text(json.dumps({"skills": ["./skills/eng/implement"]}))
        installed = self.home / ".claude/plugins/installed_plugins.json"
        installed.parent.mkdir(parents=True)
        installed.write_text(json.dumps({"plugins": {
            "pstack@cursor-plugins": [{"scope": "user", "installPath": str(self.pstack)}],
            "mattpocock-skills@mattpocock": [
                {"scope": "project", "installPath": "/nonexistent"},
                {"scope": "user", "installPath": str(self.matt)},
            ],
        }}))

        fake = self.home / "bin/claude"
        fake.parent.mkdir()
        fake.write_text(FAKE_CLAUDE)
        fake.chmod(0o755)
        self.assertEqual(self.run_script("accept").returncode, 0)

    def skill(self, path, auto=False, description="desc"):
        path.mkdir(parents=True, exist_ok=True)
        manual = "" if auto else "disable-model-invocation: true\n"
        (path / "SKILL.md").write_text(f"---\nname: {path.name}\ndescription: {description}\n{manual}---\n本文\n")

    def reply(self, rows=(), rewrites=()):
        keys = ("skill", "section", "when", "note")
        output = {
            "rows": [dict(zip(keys, r)) for r in rows],
            "rewrites": [{"id": i, "text": t} for i, t in rewrites],
        }
        (self.home / "reply.json").write_text(json.dumps({"is_error": False, "structured_output": output}))

    def run_script(self, command, **extra):
        env = {"HOME": str(self.home), "PATH": f"{self.home}/bin:/usr/bin:/bin", **extra}
        return subprocess.run([sys.executable, str(self.script), command], capture_output=True, text=True, env=env, stdin=subprocess.DEVNULL)

    def calls(self):
        path = self.home / "calls"
        return len(path.read_text().splitlines()) if path.exists() else 0

    def wait_result(self):
        result = self.home / ".local/state/skill-cheatsheet/result.json"
        for _ in range(100):
            if result.exists():
                return
            time.sleep(0.05)
        self.fail("裏の更新が終わらない")

    def assert_rejected(self, message):
        before = self.lock.read_text()
        result = self.run_script("update")
        self.assertEqual(result.returncode, 1)
        self.assertIn(message, result.stderr)
        self.assertEqual(self.sheet.read_text(), SHEET)
        self.assertEqual(self.lock.read_text(), before)

    def test_no_change_is_silent_and_free(self):
        self.assertEqual(self.run_script("check").returncode, 0)
        self.assertEqual(self.run_script("hook").stdout, "")
        self.assertEqual(self.calls(), 0)

    def test_unlisted_skill_is_not_included(self):
        self.assertNotIn("draft", self.lock.read_text())

    def test_added_skill_goes_to_end_of_chosen_table(self):
        self.skill(self.pstack / "skills/why")
        self.reply(rows=[("/pstack:why", "調べたい", "理由を知りたい", "")])
        self.assertEqual(self.run_script("update").returncode, 0)
        old = "| 昔のもの | `/pstack:old` |  |  |\n"
        self.assertEqual(self.sheet.read_text(), SHEET.replace(old, old + "| 理由を知りたい | `/pstack:why` |  |  |\n"))
        self.assertEqual(self.run_script("check").returncode, 0)

    def test_removed_skill_drops_row_and_rewrites_mention(self):
        shutil.rmtree(self.pstack / "skills/old")
        self.reply(rewrites=[(4, "- まず `/pstack:how`。")])
        self.assertEqual(self.run_script("update").returncode, 0)
        expected = SHEET.replace("| 昔のもの | `/pstack:old` |  |  |\n", "").replace("。古いなら `/pstack:old`。", "。")
        self.assertEqual(self.sheet.read_text(), expected)

    def test_changed_description_replaces_only_its_row(self):
        self.skill(self.pstack / "skills/how", description="new")
        self.reply(rows=[("/pstack:how", "", "動きを知りたい", "新しい補足")])
        self.assertEqual(self.run_script("update").returncode, 0)
        self.assertEqual(
            self.sheet.read_text(),
            SHEET.replace("| 仕組みを知りたい | `/pstack:how` |  | 手書きの補足 |", "| 動きを知りたい | `/pstack:how` |  | 新しい補足 |"),
        )

    def test_auto_flag_change_needs_no_ai(self):
        self.skill(self.pstack / "skills/how", auto=True)
        self.assertEqual(self.run_script("update").returncode, 0)
        self.assertIn("| `/pstack:how` | ○ | 手書きの補足 |", self.sheet.read_text())
        self.assertEqual(self.calls(), 0)

    def test_bad_replies_leave_files_untouched(self):
        self.skill(self.pstack / "skills/why")
        cases = {
            "実在しない": [("/pstack:why", "調べたい", "理由を知りたい", "`/pstack:ghost` と違う")],
            "書式に合いません": [("/pstack:why", "調べたい", "https://example.com を見たい", "")],
            "存在しない見出し": [("/pstack:why", "新しい節", "理由を知りたい", "")],
            "過不足": [],
        }
        for message, rows in cases.items():
            with self.subTest(message):
                self.reply(rows=rows)
                self.assert_rejected(message)

    def test_missing_plugin_is_not_treated_as_removal(self):
        shutil.rmtree(self.pstack)
        self.assert_rejected("1 件も見つかりません")
        self.assertIn("確認できませんでした", self.run_script("hook").stdout)

    def test_hook_updates_in_background_and_reports_once(self):
        self.skill(self.pstack / "skills/why")
        self.reply(rows=[("/pstack:why", "調べたい", "理由を知りたい", "")])
        self.assertIn("裏で更新", json.loads(self.run_script("hook").stdout)["systemMessage"])
        self.wait_result()
        self.assertIn("/pstack:why", self.sheet.read_text())
        self.assertIn("更新しました（追加 1）", self.run_script("hook").stdout)
        self.assertEqual(self.run_script("hook").stdout, "")

    def test_hook_does_not_retry_failed_update(self):
        self.skill(self.pstack / "skills/why")
        self.reply()
        self.run_script("hook")
        self.wait_result()
        for _ in range(2):
            self.assertIn("更新できませんでした", self.run_script("hook").stdout)
        self.assertEqual(self.calls(), 1)

    def test_hook_ignores_work_account(self):
        self.skill(self.pstack / "skills/why")
        self.assertEqual(self.run_script("hook", CLAUDE_CONFIG_DIR=str(self.home / ".claude-work")).stdout, "")
        self.assertEqual(self.calls(), 0)

    def test_child_does_not_inherit_proxy(self):
        fake = self.home / "bin/claude"
        fake.write_text(FAKE_CLAUDE + 'env > "$HOME/env"\n')
        self.skill(self.pstack / "skills/why")
        self.reply(rows=[("/pstack:why", "調べたい", "理由を知りたい", "")])
        self.run_script("update", ANTHROPIC_BASE_URL="http://127.0.0.1:8317")
        self.assertNotIn("ANTHROPIC", (self.home / "env").read_text())


if __name__ == "__main__":
    unittest.main()
