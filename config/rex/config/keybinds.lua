-- キーの割り当てはここに集める。Ghostty+herdr と同じ操作にする。
-- Rex の既定は基本そのまま使い、Ghostty+herdr と食い違う Cmd+1..9（Rex は全セッション通しの番号）、
-- Cmd+Shift+W（Rex はウィンドウを閉じる）、Cmd+R（Rex はセッションの再読み込み）、
-- Cmd+N（Rex はセッションの名前を自動で付ける）だけ差し替える。
-- Cmd+D / Cmd+Shift+D / Cmd+T / Cmd+W / Cmd+= / Cmd+- / Cmd+0 は既定が Ghostty+herdr と同じなので足さない。
-- 言葉の対応: herdr のワークスペース = Rex のセッション、タブ = タブ（Rex の window）、ペイン = ペイン（Rex の block）
local move = require("config.move")

-- ---- Cmd・Alt のキー（Ghostty の herdr.conf と herdr の単独キー）----
for n = 1, 9 do
  rex.bind("cmd+" .. n, "tab_goto", { index = n })
  rex.bind("alt+" .. n, "tab_goto", { index = n })
end
rex.bind("cmd+shift+w", "session_close_checked")
rex.bind("cmd+s", "client.sidebar.toggle")
rex.bind("cmd+r", "client.config.reload")
rex.bind("cmd+n", "session_new_here")
rex.bind("alt+enter", "client.window.fullscreen.toggle")
rex.bind("alt+;", "pane.zoom")
rex.bind("ctrl+shift+g", "lazygit_float")

-- ペイン移動とリサイズ（前面が nvim ならキーを nvim に渡す）
for key, direction in pairs{ h = "left", j = "down", k = "up", l = "right" } do
  rex.bind("alt+" .. key, move.focus(direction))
  rex.bind("alt+shift+" .. key, move.resize(direction))
end

-- ---- Ctrl+Q で始まるキー（herdr の prefix）----
-- Ctrl+Q は続け押しの 1 打目になり端末に届かないので、2 回押しで送る
rex.bind("ctrl+q>ctrl+q", "pane.send_key", { key = "ctrl+q" })

-- { キー, アクション, 引数 }。nav = false 以外はナビゲートモードでも prefix なしで効く（herdr と同じ）
local PREFIX = {
  -- herdr の自作コマンド（[[keys.command]]）と、既定から変えたキー
  { "g", "lazygit_float" },
  { "y", "yazi_float" },
  { "t", "shell_float" },
  { "shift+c", "claude_float" },
  { "u", "open_clipboard_url" },
  { "f", "project_open" },
  { "w", "session.switch" },
  { "0", "init_panes" },
  { "i", "client.key_hints.show" },
  -- 承認待ちコンソールの代わりに Activity（一覧から承認する機能は無い）
  { "b", "client.sidebar.activity.toggle" },
  { "m", "pane.go_to" },
  { "d", "client.sidebar.toggle" },
  { "r", "client.mode.enter", { name = "resize" } },
  { "alt+x", "session_close_checked" },
  -- herdr の既定キー
  { "c", "client.tab.new" },
  { "n", "client.tab.next" },
  { "p", "client.tab.previous" },
  { "shift+x", "client.tab.close" },
  { "shift+t", "client.tab.rename" },
  { "x", "pane.close" },
  { "v", "pane.split.right" },
  { "-", "pane.split.down" },
  { "z", "pane.zoom" },
  { "shift+p", "pane.rename" },
  { "[", "pane.copy_mode.enter" },
  { "shift+/", "client.key_hints.show" },
  { "s", "client.settings" },
  { "shift+r", "client.config.reload" },
  { "shift+n", "session_new_here" },
  { "shift+w", "session.rename" },
  { "shift+d", "session_close_checked" },
  { "h", "pane.focus.left", nav = false },
  { "j", "pane.focus.down", nav = false },
  { "k", "pane.focus.up", nav = false },
  { "l", "pane.focus.right", nav = false },
  { "tab", "pane.focus_next", nav = false },
  { "shift+tab", "pane.focus_previous", nav = false },
}

for _, b in ipairs(PREFIX) do
  rex.bind("ctrl+q>" .. b[1], b[2], b[3])
  if b.nav ~= false then
    rex.bind("nav/" .. b[1], "nav_run", { action = b[2], args = b[3] })
  end
end

-- 現在のタブを N ペインに分割（ナビゲートモードでは数字がセッション移動になるので使えない）
for n = 2, 8 do
  rex.bind("ctrl+q>" .. n, "split_layout", { count = n })
end

-- ---- ナビゲートモード（herdr の prefix+space）----
-- 数字でセッションへ移る。↑/↓ でセッションを切り替え、h/j/k/l・←/→ でペインを移る（モードは続く）。
-- Tab / Shift+Tab は次・前のペインへ移って抜ける。Esc / Enter / Ctrl+[ / Ctrl+Q で抜ける
rex.mode("nav", { exclusive = true })
rex.bind("ctrl+q>space", "client.mode.enter", { name = "nav" })
for n = 1, 9 do
  rex.bind("nav/" .. n, "session_goto", { index = n })
end
rex.bind("nav/up", "session.previous")
rex.bind("nav/down", "session.next")
for key, direction in pairs{ h = "left", j = "down", k = "up", l = "right", left = "left", right = "right" } do
  rex.bind("nav/" .. key, "pane.focus." .. direction)
end
rex.bind("nav/tab", "nav_run", { action = "pane.focus_next" })
rex.bind("nav/shift+tab", "nav_run", { action = "pane.focus_previous" })
for _, key in ipairs{ "enter", "ctrl+[", "ctrl+q" } do
  rex.bind("nav/" .. key, "client.mode.exit")
end

-- ---- リサイズモード（herdr の prefix+r）----
-- h/j/k/l・矢印で 5%、Shift 付きで 1%。Esc / Enter / r で抜ける
rex.mode("resize", { exclusive = true })
for key, direction in pairs{ h = "left", j = "down", k = "up", l = "right", left = "left", down = "down", up = "up", right = "right" } do
  rex.bind("resize/" .. key, "pane.resize", { direction = direction })
  rex.bind("resize/shift+" .. key, "pane.resize", { direction = direction, amount = move.resize_fine })
end
for _, key in ipairs{ "enter", "r" } do
  rex.bind("resize/" .. key, "client.mode.exit")
end
