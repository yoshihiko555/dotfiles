-- クリップボードの URL を開く（コピーモードで yank したあとに使う）
local util = require("config.util")

util.action{
  name  = "open_clipboard_url",
  title = "クリップボードの URL を開く",
  run   = function()
    local r = util.check(rex.exec({ "/usr/bin/pbpaste" }))
    local url = (r.stdout or ""):match("^%s*(.-)%s*$")
    if url == "" then error("クリップボードが空です", 0) end
    local o = util.check(rex.exec({ "/usr/bin/open", url }))
    if not o.ok then error("open: " .. (o.stderr or ""), 0) end
  end,
}
