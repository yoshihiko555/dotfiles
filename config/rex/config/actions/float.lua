-- herdr の popup に当たるもの。フォーカスしているペインのディレクトリで、フローティングのペインに開く
local util = require("config.util")

local function float(name, title, command, size)
  util.action{
    name  = name,
    title = title,
    run   = function(ctx)
      local margin = (1 - size) / 2
      util.check(rex.session.new_layer{
        bounds = { margin, margin, size, size },
        layout = rex.layout.block{
          flavor  = util.shell,
          options = { command = command, cwd = util.focused_cwd(ctx) },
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
