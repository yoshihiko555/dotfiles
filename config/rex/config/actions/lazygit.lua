local util = require("config.util")

rex.action{
  name  = "lazygit_float",
  title = "lazygit をフローティングで開く",
  run   = function(ctx)
    local _, err = rex.session.new_layer{
      bounds = { 0.1, 0.1, 0.8, 0.8 },
      layout = rex.layout.block{
        flavor  = util.terminal .. ".shell",
        options = { command = { "lazygit" }, cwd = util.focused_cwd(ctx) },
      },
      focus = true,
    }
    if err ~= nil then error(err, 0) end
  end,
}
