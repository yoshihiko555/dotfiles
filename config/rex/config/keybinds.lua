-- キーの割り当てはここに集める。
-- Rex の既定は変えず、空いているキーと Ctrl+Q で始まる続け押し（herdr の prefix と同じ）だけに割り当てる。
-- Cmd+D / Cmd+Shift+D / Cmd+T / Cmd+W / Cmd+1..9 は Rex の既定が Ghostty+herdr と同じなので足さない。
local move = require("config.move")

-- Ctrl+Q は続け押しの 1 打目になり端末に届かないので、2 回押しで送る
rex.bind("ctrl+q>ctrl+q", "pane.send_key", { key = "ctrl+q" })

-- ---- herdr の自作コマンド（[[keys.command]]）----
rex.bind("ctrl+shift+g", "lazygit_float")
rex.bind("ctrl+q>g", "lazygit_float")
rex.bind("ctrl+q>y", "yazi_float")
rex.bind("ctrl+q>t", "shell_float")
rex.bind("ctrl+q>shift+c", "claude_float")
rex.bind("ctrl+q>u", "open_clipboard_url")
rex.bind("ctrl+q>f", "project_open")
for n = 2, 8 do
  rex.bind("ctrl+q>" .. n, "split_layout", { count = n })
end
rex.bind("ctrl+q>0", "init_panes")
rex.bind("ctrl+q>i", "client.key_hints.show")
-- 承認待ちコンソールの代わりに Activity（一覧から承認する機能は無い）
rex.bind("ctrl+q>b", "client.sidebar.activity.toggle")

-- ---- herdr の組み込みキー ----
rex.bind("alt+;", "pane.zoom")
rex.bind("ctrl+q>w", "session.switch")
rex.bind("ctrl+q>space", "session.switch")
rex.bind("ctrl+q>m", "pane.go_to")
rex.bind("ctrl+q>d", "client.sidebar.toggle")
rex.bind("cmd+s", "client.sidebar.toggle")
rex.bind("alt+enter", "client.window.fullscreen.toggle")

-- リサイズモード（herdr の prefix+r）。h/j/k/l で 5%、Esc で抜ける
rex.bind("ctrl+q>r", "client.mode.enter", { name = "resize" })
for key, direction in pairs{ h = "left", j = "down", k = "up", l = "right" } do
  rex.bind("resize/" .. key, "pane.resize", { direction = direction })
  rex.bind("resize/shift+" .. key, "pane.resize", { direction = direction, amount = move.resize_fine })
end

-- ---- ペイン移動（前面が nvim ならキーを nvim に渡す）----
for key, direction in pairs{ h = "left", j = "down", k = "up", l = "right" } do
  rex.bind("alt+" .. key, move.focus(direction))
  rex.bind("alt+shift+" .. key, move.resize(direction))
end
