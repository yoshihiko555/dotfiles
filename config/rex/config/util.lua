-- アクションから使う共通の関数
local M = {}

M.terminal = "com.superlogical.terminal"

-- フォーカスしているペインのフォアグラウンドのプロセスがいるディレクトリ
function M.focused_cwd(ctx)
  local p = rex.block.call(M.terminal, "process", { block_id = ctx.block_id })
  return p and p.foreground and p.foreground.cwd or nil
end

return M
