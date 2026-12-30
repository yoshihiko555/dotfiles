-- herdr の popup に当たるもの。フォーカスしているペインのディレクトリで、フローティングのペインに開く
local util = require("config.util")
local help = require("config.help")

-- env は省けるほか、開くたびに環境変数の表を返す関数を渡せる
local function float(name, title, command, size, env)
  util.action{
    name  = name,
    title = title,
    run   = function(ctx)
      local margin = (1 - size) / 2
      util.check(rex.session.new_layer{
        bounds = { margin, margin, size, size },
        layout = rex.layout.block{
          flavor  = util.shell,
          options = { command = command, cwd = util.focused_cwd(ctx), env = env and env() or nil },
        },
        focus = true,
      })
    end,
  }
end

float("lazygit_float", "lazygit をフローティングで開く", { "lazygit" }, 0.8)
float("yazi_float", "yazi をフローティングで開く", { "yazi" }, 0.9)
float("shell_float", "使い捨てのシェルをフローティングで開く", nil, 0.8)
float("claude_float", "Claude Code をフローティングで開く", { "claude" }, 0.9)

-- 操作表は herdr と共用。先頭に出す Rex のキー一覧は、開くたびに keybinds.lua の割り当てから作る
float("cheatsheet_float", "操作表をフローティングで開く",
  { os.getenv("HOME") .. "/.config/herdr/bin/herdr-cheatsheet" }, 0.9, function()
    local path = (os.getenv("TMPDIR") or "/tmp"):gsub("/$", "") .. "/rex-cheatsheet-generated.md"
    local f = util.check(io.open(path, "w"))
    f:write(help.markdown())
    f:close()
    return { REX_CHEATSHEET_MD = path }
  end)
