-- アクションから使う共通の関数
local M = {}

M.terminal = "com.superlogical.terminal"
M.shell = M.terminal .. ".shell"

-- フォーカスしているペインのフォアグラウンドのプロセスがいるディレクトリ
function M.focused_cwd(ctx)
  local p = rex.block.call(M.terminal, "process", { block_id = ctx.block_id })
  return p and p.foreground and p.foreground.cwd or nil
end

-- rex.exec はシェルを通さず、Rex.app が起動したサーバーの PATH には Homebrew や Nix が無い。
-- ログインシェル経由で動かす
function M.sh(cmd)
  local r, err = rex.exec({ "/bin/zsh", "-lc", cmd })
  if r == nil then error(err, 0) end
  if not r.ok then error(cmd .. ": " .. ((r.stderr or "") ~= "" and r.stderr or ("exit " .. tostring(r.code))), 0) end
  return r.stdout
end

-- 呼び出しの失敗をアクションのエラーにする
function M.check(result, err)
  if result == nil then error(err, 0) end
  return result
end

-- 端末にコマンドを打ち込んで Enter を押す
function M.type_line(block_id, line)
  M.check(rex.block.call(M.terminal, "write", { block_id = block_id, data = line .. "\r" }))
end

-- session.view のレイアウトの木から、ブロックとその位置（rect = { x, y, w, h }）を集める
local function collect(node, out)
  if node == nil then return end
  if node.split ~= nil then
    collect(node.split.before, out)
    collect(node.split.after, out)
  elseif node.block_id ~= nil then
    table.insert(out, { id = node.block_id, x = node.rect[1], y = node.rect[2] })
  end
end

local function contains(blocks, id)
  for _, b in ipairs(blocks) do
    if b.id == id then return true end
  end
  return false
end

-- ctx のブロックがあるタブ（Rex の window）の、フローティングを除いたブロックを
-- 左上→右上→左下→右下の順に返す
function M.window_blocks(ctx)
  local view = M.check(rex.session.view{})
  for _, win in ipairs(view.windows or {}) do
    local blocks = {}
    for _, layer in ipairs(win.layers or {}) do
      if layer.kind == "tiled" then collect(layer.layout, blocks) end
    end
    if contains(blocks, ctx.block_id) then
      table.sort(blocks, function(a, b)
        if math.abs(a.y - b.y) > 1e-6 then return a.y < b.y end
        return a.x < b.x
      end)
      return blocks, win
    end
  end
  error("フォーカスしているペインのタブが見つかりません", 0)
end

return M
