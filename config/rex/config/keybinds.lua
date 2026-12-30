-- キーの割り当てはここに集める。Ghostty+herdr と同じ操作にする。
-- 説明は操作表（Ctrl+Q → i）に出る。bind(説明, キー, アクション, 引数)
-- Rex の既定は基本そのまま使い、Ghostty+herdr と食い違う Cmd+1..9（Rex は全セッション通しの番号）、
-- Cmd+Shift+W（Rex はウィンドウを閉じる）、Cmd+R（Rex はセッションの再読み込み）、
-- Cmd+N（Rex はセッションの名前を自動で付ける）だけ差し替える。
-- Cmd+D / Cmd+Shift+D / Cmd+T / Cmd+W / Cmd+= / Cmd+- / Cmd+0 は既定が Ghostty+herdr と同じなので足さない。
-- 言葉の対応: herdr のワークスペース = Rex のセッション、タブ = タブ（Rex の window）、ペイン = ペイン（Rex の block）
local move = require("config.move")
local help = require("config.help")
local bind = help.bind

-- Cmd・Alt のキー（Ghostty の herdr.conf と herdr の単独キー）
help.section("単独キー")
for n = 1, 9 do bind("n 番目のタブへ", "cmd+" .. n, "tab_goto", { index = n }) end
for n = 1, 9 do bind("n 番目のタブへ（Alt）", "alt+" .. n, "tab_goto", { index = n }) end
bind("セッションを閉じる（実行中のものがあれば確認）", "cmd+shift+w", "session_close_checked")
bind("サイドバーの開閉", "cmd+s", "client.sidebar.toggle")
bind("設定の再読み込み", "cmd+r", "client.config.reload")
bind("今のディレクトリで新しいセッション", "cmd+n", "session_new_here")
bind("フルスクリーンの切り替え", "alt+enter", "client.window.fullscreen.toggle")
bind("ペインのズーム", "alt+;", "pane.zoom")
bind("lazygit", "ctrl+shift+g", "lazygit_float")

-- ペイン移動とリサイズ（前面が nvim ならキーを nvim に渡す）
local HJKL = { { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" } }
local ARROWS = { { "left", "left" }, { "down", "down" }, { "up", "up" }, { "right", "right" } }
for _, k in ipairs(HJKL) do bind("左・下・上・右のペインへ（nvim の中では nvim に渡す）", "alt+" .. k[1], move.focus(k[2])) end
for _, k in ipairs(HJKL) do bind("ペインの大きさを 1% 変える（nvim の中では nvim に渡す）", "alt+shift+" .. k[1], move.resize(k[2])) end

-- 割り当てずに使う Rex の既定のキー
help.doc("ペインを右に分割（既定）", "cmd+d")
help.doc("ペインを下に分割（既定）", "cmd+shift+d")
help.doc("新しいタブ（既定）", "cmd+t")
help.doc("ペインを閉じる（既定）", "cmd+w")
help.doc("文字を大きく・小さく・元に戻す（既定）", "cmd+=")
help.doc("文字を大きく・小さく・元に戻す（既定）", "cmd+-")
help.doc("文字を大きく・小さく・元に戻す（既定）", "cmd+0")

-- Ctrl+Q で始まるキー（herdr の prefix）
-- Ctrl+Q は続け押しの 1 打目になり端末に届かないので、2 回押しで送る
help.section("Ctrl+Q に続けて押すキー")
bind("ペインのアプリへ Ctrl+Q を送る", "ctrl+q>ctrl+q", "pane.send_key", { key = "ctrl+q" })

-- { キー, 説明, アクション, 引数 }。nav = false 以外はナビゲートモードでも prefix なしで効く（herdr と同じ）
local PREFIX = {
  -- herdr の自作コマンド（[[keys.command]]）と、既定から変えたキー
  { "g", "lazygit", "lazygit_float" },
  { "y", "yazi（今のディレクトリを開く）", "yazi_float" },
  { "t", "使い捨てのシェル", "shell_float" },
  { "shift+c", "Claude Code", "claude_float" },
  { "u", "クリップボードの URL を開く", "open_clipboard_url" },
  { "f", "プロジェクトを選んでセッションで開く", "project_open" },
  { "w", "セッションを選んで切り替え", "session.switch" },
  { "0", "ペイン数に応じて nvim / claude / codex を起動", "init_panes" },
  { "i", "操作表（この画面）", "cheatsheet_float" },
  -- 承認待ちコンソールの代わりに Activity（一覧から承認する機能は無い）
  { "b", "Activity（エージェントの状態）の切り替え", "client.sidebar.activity.toggle" },
  { "m", "Go to Anything（1.0.1 では動かない）", "pane.go_to" },
  { "d", "サイドバーの開閉", "client.sidebar.toggle" },
  { "r", "リサイズモード", "client.mode.enter", { name = "resize" } },
  { "alt+x", "セッションを閉じる（実行中のものがあれば確認）", "session_close_checked" },
  -- herdr の既定キー
  { "c", "新しいタブ", "client.tab.new" },
  { "n", "次のタブ", "client.tab.next" },
  { "p", "前のタブ", "client.tab.previous" },
  { "shift+x", "タブを閉じる", "client.tab.close" },
  { "shift+t", "タブの名前を変える", "client.tab.rename" },
  { "x", "ペインを閉じる", "pane.close" },
  { "v", "ペインを右に分割", "pane.split.right" },
  { "-", "ペインを下に分割", "pane.split.down" },
  { "z", "ペインのズーム", "pane.zoom" },
  { "shift+p", "ペインの名前を変える", "pane.rename" },
  { "[", "コピーモード", "pane.copy_mode.enter" },
  { "shift+/", "Rex のキー一覧（?）", "client.key_hints.show" },
  { "s", "設定画面", "client.settings" },
  { "shift+r", "設定の再読み込み", "client.config.reload" },
  { "shift+n", "今のディレクトリで新しいセッション", "session_new_here" },
  { "shift+w", "セッションの名前を変える", "session.rename" },
  { "shift+d", "セッションを閉じる（実行中のものがあれば確認）", "session_close_checked" },
  { "h", "左のペインへ", "pane.focus.left", nav = false },
  { "j", "下のペインへ", "pane.focus.down", nav = false },
  { "k", "上のペインへ", "pane.focus.up", nav = false },
  { "l", "右のペインへ", "pane.focus.right", nav = false },
  { "tab", "次のペインへ", "pane.focus_next", nav = false },
  { "shift+tab", "前のペインへ", "pane.focus_previous", nav = false },
}

for _, b in ipairs(PREFIX) do
  bind(b[2], "ctrl+q>" .. b[1], b[3], b[4])
  if b.nav ~= false then
    rex.bind("nav/" .. b[1], "nav_run", { action = b[3], args = b[4] })
  end
end

-- 現在のタブを N ペインに分割（ナビゲートモードでは数字がセッション移動になるので使えない）
for n = 2, 8 do
  bind("1 ペインのタブを n 分割", "ctrl+q>" .. n, "split_layout", { count = n })
end

-- ナビゲートモード（herdr の prefix+space）
-- 数字でセッションへ移る。↑/↓ でセッションを切り替え、h/j/k/l・←/→ でペインを移る（モードは続く）。
-- Tab / Shift+Tab は次・前のペインへ移って抜ける。Esc / Enter / Ctrl+[ / Ctrl+Q で抜ける
rex.mode("nav", { exclusive = true })
bind("ナビゲートモード", "ctrl+q>space", "client.mode.enter", { name = "nav" })

help.section("ナビゲートモード（Ctrl+Q → Space）",
  "Ctrl+Q に続けて押すキーは、1〜9 と h/j/k/l・Tab を除いて Ctrl+Q なしで効き、実行するとモードを抜ける。")
for n = 1, 9 do bind("n 番目のセッションへ移って抜ける", "nav/" .. n, "session_goto", { index = n }) end
bind("前・次のセッションへ", "nav/up", "session.previous")
bind("前・次のセッションへ", "nav/down", "session.next")
for _, k in ipairs(HJKL) do bind("左・下・上・右のペインへ", "nav/" .. k[1], "pane.focus." .. k[2]) end
bind("左・右のペインへ", "nav/left", "pane.focus.left")
bind("左・右のペインへ", "nav/right", "pane.focus.right")
bind("次・前のペインへ移って抜ける", "nav/tab", "nav_run", { action = "pane.focus_next" })
bind("次・前のペインへ移って抜ける", "nav/shift+tab", "nav_run", { action = "pane.focus_previous" })
for _, key in ipairs{ "enter", "ctrl+[", "ctrl+q" } do bind("抜ける", "nav/" .. key, "client.mode.exit") end
help.doc("抜ける", "escape")

-- リサイズモード（herdr の prefix+r）
rex.mode("resize", { exclusive = true })
help.section("リサイズモード（Ctrl+Q → r）")
for _, keys in ipairs{ HJKL, ARROWS } do
  local by = keys == HJKL and "" or "（矢印）"
  for _, k in ipairs(keys) do
    bind("5% ずつ変える" .. by, "resize/" .. k[1], "pane.resize", { direction = k[2] })
  end
  for _, k in ipairs(keys) do
    bind("1% ずつ変える" .. by, "resize/shift+" .. k[1], "pane.resize", { direction = k[2], amount = move.resize_fine })
  end
end
for _, key in ipairs{ "enter", "r" } do bind("抜ける", "resize/" .. key, "client.mode.exit") end
help.doc("抜ける", "escape")
