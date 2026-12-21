-- Alt+H/J/K/L のペイン移動と Alt+Shift+H/J/K/L のリサイズ（herdr-smart-move に当たる）。
-- 前面が vim / nvim 系なら false を返してキーを端末に渡し、smart-splits.nvim に任せる
local util = require("config.util")

local M = {}

-- 細かい方の刻み（分割の幅に対する %）。粗い方は Ctrl+Q → r のリサイズモード（5%）
M.resize_fine = 1

-- tmux の smart-splits.conf の `(\S+\/)?g?(view|n?vim?x?)(diff)?$` と同じ名前
local VIM = { view = true, vi = true, vim = true, vix = true, vimx = true, nvi = true, nvim = true, nvix = true, nvimx = true }

local function vim_name(s)
  if type(s) ~= "string" then return false end
  local base = ((s:match("^%S+") or ""):match("([^/]*)$")):lower()
  local core = base:gsub("diff$", "")
  if VIM[core] then return true end
  return core:sub(1, 1) == "g" and VIM[core:sub(2)] == true
end

local function foreground_is_vim(ctx)
  local p = rex.block.call(util.terminal, "process", { block_id = ctx.block_id })
  local fg = p and p.foreground
  return fg ~= nil and (vim_name(fg.name) or vim_name(fg.argv0))
end

-- ブロックまでの split を根から順に返す。無ければ nil
local function ancestors(node, id)
  if node.block_id ~= nil then return node.block_id == id and {} or nil end
  for _, side in ipairs{ "before", "after" } do
    local path = ancestors(node.split[side], id)
    if path ~= nil then
      table.insert(path, 1, node.split)
      return path
    end
  end
  return nil
end

local function first_block(node)
  if node.block_id ~= nil then return node.block_id end
  return first_block(node.split.before)
end

-- ブロックに近い方から、向きの合う split の境目を動かす（pane.resize と同じく分割の幅に対する %）
local function resize_pane(ctx, direction)
  local axis = (direction == "left" or direction == "right") and "horizontal" or "vertical"
  local sign = (direction == "left" or direction == "up") and -1 or 1
  local view = util.check(rex.session.view{})
  for _, win in ipairs(view.windows or {}) do
    for _, layer in ipairs(win.layers or {}) do
      local path = layer.kind == "tiled" and ancestors(layer.layout, ctx.block_id) or nil
      if path ~= nil then
        for i = #path, 1, -1 do
          local split = path[i]
          if split.direction == axis then
            local ratio = math.min(0.95, math.max(0.05, split.ratio + sign * M.resize_fine / 100))
            util.check(rex.session.resize_pane{
              direction       = axis,
              before_block_id = first_block(split.before),
              after_block_id  = first_block(split.after),
              ratio           = ratio,
            })
            return
          end
        end
        return
      end
    end
  end
end

-- キーに割り当てた Lua 関数では ctx.client_id が無く、クライアントに頼めない。サーバー側のメソッドで動かす
function M.focus(direction)
  return function(ctx)
    if foreground_is_vim(ctx) then return false end
    util.check(rex.session.focus_direction{ direction = direction })
    return true
  end
end

function M.resize(direction)
  return function(ctx)
    if foreground_is_vim(ctx) then return false end
    resize_pane(ctx, direction)
    return true
  end
end

return M
