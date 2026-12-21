-- タブ・セッションの移動（herdr の switch_tab とナビゲートモードに当たる）と、セッションを閉じる操作
local util = require("config.util")

-- 今のセッションの n 番目のタブへ移る。無い番号なら何もしない。
-- Rex 既定の client.tab.goto は全セッションを通した番号なので使わない
util.action{
  name  = "tab_goto",
  title = "今のセッションの n 番目のタブへ移る",
  args  = { index = "integer" },
  run   = function(ctx, args)
    local view = util.check(rex.session.view{})
    local win = (view.windows or {})[args.index]
    if win == nil then return end
    rex.client.queue("session.select", { session_id = ctx.session_id, window_id = win.window_id })
  end,
}

-- n 番目のセッションへ移ってナビゲートモードを抜ける。無い番号なら何もしない
util.action{
  name  = "session_goto",
  title = "n 番目のセッションへ移る",
  args  = { index = "integer" },
  run   = function(_, args)
    local s = (util.check(rex.call("session.list", {})).sessions or {})[args.index]
    if s == nil then return end
    rex.client.queue("client.mode.exit")
    rex.client.queue("session.select", { session_id = s.session_id })
  end,
}

-- ナビゲートモードから prefix の操作を実行し、モードを抜ける
util.action{
  name  = "nav_run",
  title = "ナビゲートモードを抜けて操作を実行する",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue("client.mode.exit")
    local run = util.runs[args.action]
    if run then return run(ctx, args.args or {}) end
    if args.args then
      rex.client.queue(args.action, args.args)
    else
      rex.client.queue(args.action)
    end
  end,
}

-- 今のセッションを閉じる。シェル以外が動いているペインがあれば確かめる（herdr-kill-workspace-checked に当たる）
util.action{
  name  = "session_close_checked",
  title = "セッションを閉じる（実行中のものがあれば確認）",
  run   = function()
    local running, seen = {}, {}
    for _, b in ipairs(util.session_blocks()) do
      local name = util.foreground_name(b.id)
      if name and not util.is_shell(name) and not seen[name] then
        seen[name] = true
        table.insert(running, name)
      end
    end
    if #running > 0 then
      local choice = rex.ui.pick{
        title = "実行中: " .. table.concat(running, ", ") .. "。セッションを閉じますか",
        items = {
          { id = "cancel", title = "やめる" },
          { id = "close", title = "閉じる" },
        },
      }
      if choice ~= "close" then return end
    end
    rex.client.queue("session.close")
  end,
}
