-- キーの割り当てはここに集める。
-- Rex の既定は変えず、空いているキーと Ctrl+Q で始まる続け押しだけに割り当てる。

rex.bind("ctrl+shift+g", "lazygit_float")
rex.bind("ctrl+q>g", "lazygit_float")
-- Ctrl+Q は続け押しの 1 打目になり端末に届かないので、2 回押しで送る
rex.bind("ctrl+q>ctrl+q", "pane.send_key", { key = "ctrl+q" })
