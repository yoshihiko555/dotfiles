-- herdr-split-layout（1 ペインのタブを N 分割）と herdr-init-panes（ペイン数に応じて nvim / claude / codex を起動）
local util = require("config.util")

-- target を分割して、新しいペインの ID を返す。ratio は分割元に残す割合。フォーカスは動かさない
local function split(cwd, target, direction, ratio)
  local res = util.check(rex.session.new_split{
    anchor_id = target,
    direction = direction == "right" and "horizontal" or "vertical",
    side      = "after",
    ratio     = ratio,
    layout    = rex.layout.block{ flavor = util.shell, options = { cwd = cwd } },
  })
  local id = res.block_ids and res.block_ids[1]
  if id == nil then error("new_split の結果からペインの ID を読めません: " .. rex.json.encode(res), 0) end
  return id
end

-- 番号は左上→右上→左下→右下（herdr-split-layout の図と同じ）
local LAYOUTS = {
  [2] = function(s, p1)
    s(p1, "right", 0.5)
  end,
  [3] = function(s, p1)
    local p2 = s(p1, "right", 0.5)
    s(p2, "down", 0.5)
  end,
  [4] = function(s, p1)
    local p2 = s(p1, "right", 0.5)
    s(p1, "down", 0.5)
    s(p2, "down", 0.5)
  end,
  [5] = function(s, p1)
    local bottom = s(p1, "down", 0.5)
    s(p1, "right", 0.5)
    local br = s(bottom, "right", 0.33)
    s(br, "right", 0.5)
  end,
  [6] = function(s, p1)
    local bottom = s(p1, "down", 0.5)
    local tr = s(p1, "right", 0.33)
    s(tr, "right", 0.5)
    local br = s(bottom, "right", 0.33)
    s(br, "right", 0.5)
  end,
  [7] = function(s, p1)
    local bottom = s(p1, "down", 0.5)
    local tr = s(p1, "right", 0.33)
    s(tr, "right", 0.5)
    local br = s(bottom, "right", 0.5)
    s(bottom, "right", 0.5)
    s(br, "right", 0.5)
  end,
  [8] = function(s, p1)
    local bottom = s(p1, "down", 0.5)
    local tr = s(p1, "right", 0.5)
    s(p1, "right", 0.5)
    s(tr, "right", 0.5)
    local br = s(bottom, "right", 0.5)
    s(bottom, "right", 0.5)
    s(br, "right", 0.5)
  end,
}

rex.action{
  name  = "split_layout",
  title = "1 ペインのタブを N 分割する",
  args  = { count = "integer" },
  run   = function(ctx, args)
    local n = args.count
    if LAYOUTS[n] == nil then error("分割数は 2〜8: " .. tostring(n), 0) end
    local blocks = util.window_blocks(ctx)
    if #blocks ~= 1 then error("1 ペインのタブでのみ分割できます（今は " .. #blocks .. " ペイン）", 0) end
    local cwd = util.focused_cwd(ctx)
    LAYOUTS[n](function(target, direction, ratio)
      return split(cwd, target, direction, ratio)
    end, ctx.block_id)
  end,
}

local PROGRAMS = {
  [2] = { "nvim" },
  [3] = { "nvim", "claude" },
  [4] = { "claude", "codex" },
}

local SHELLS = { bash = true, zsh = true, fish = true, sh = true, dash = true }

local function shell_only(block_id)
  local p = util.check(rex.block.call(util.terminal, "process", { block_id = block_id }))
  local fg = p.foreground
  local name = fg and (fg.name or ""):match("([^/]+)$")
  return name ~= nil and SHELLS[name:gsub("^%-", "")] == true
end

rex.action{
  name  = "init_panes",
  title = "ペイン数に応じて nvim / claude / codex を起動する",
  run   = function(ctx)
    local blocks = util.window_blocks(ctx)
    local programs = PROGRAMS[#blocks]
    if programs == nil then error(#blocks .. " ペインには未対応です（対応: 2, 3, 4）", 0) end

    local cwd = util.focused_cwd(ctx) or ""
    if cwd:sub(1, #(os.getenv("HOME") .. "/ghq/")) ~= os.getenv("HOME") .. "/ghq/" then
      error("ghq のリポジトリの中でのみ実行できます（" .. cwd .. "）", 0)
    end
    for _, b in ipairs(blocks) do
      if not shell_only(b.id) then error("シェル以外が動いているペインがあります", 0) end
    end

    for i, b in ipairs(blocks) do
      if b.id ~= ctx.block_id then util.type_line(b.id, "cd '" .. cwd .. "'") end
      if programs[i] then util.type_line(b.id, programs[i]) end
    end
  end,
}
