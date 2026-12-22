-- ghq のリポジトリと .worktrees のディレクトリでセッションを開く（herdr-sessionizer に当たる。
-- herdr のワークスペースが Rex のセッション）。セッションの名前はリポジトリ名にし、
-- 同じ名前のセッションがあれば、そこへ移る
-- （名前が重なるリポジトリは owner を付けて分ける。セッションの名前を変えると別物として開く）
local util = require("config.util")

local REPO_LIST = os.getenv("HOME") .. "/ghq/github.com/yoshihiko555/dotfiles/scripts/repo-list.sh"

local function short_name(kind, label, path)
  if kind == "worktree" then
    -- "owner/repo:branch" → "repo/branch"
    local repo, branch = label:match("([^/]+):([^/]+)$")
    if repo then return repo .. "/" .. branch end
  end
  return path:match("([^/]+)$")
end

-- 短い名前が重なるときだけ使う: "host/owner/repo:branch" → "owner/repo/branch"
local function long_name(label)
  return ((label:match("^[^/]+/(.+)$") or label):gsub(":", "/"))
end

-- ピッカーの項目と、パスごとのセッション名
local function projects()
  local items, names, labels, count = {}, {}, {}, {}
  for line in util.sh("bash '" .. REPO_LIST .. "'"):gmatch("[^\n]+") do
    local kind, label, path = line:match("^([^\t]+)\t([^\t]+)\t(.+)$")
    if kind and #items < 2000 then
      table.insert(items, {
        id     = path,
        title  = label,
        icon   = kind == "worktree" and "branch" or "folder",
        detail = kind == "worktree" and "worktree" or nil,
      })
      local name = short_name(kind, label, path)
      names[path], labels[path] = name, label
      count[name] = (count[name] or 0) + 1
    end
  end
  for path, name in pairs(names) do
    if count[name] > 1 then names[path] = long_name(labels[path]) end
  end
  return items, names
end

-- name のセッションへ移る。無ければ path で作ってから移る
local function open_session(name, path)
  for _, s in ipairs(util.check(rex.call("session.list", {})).sessions or {}) do
    if s.label == name then
      rex.client.queue("session.select", { session_id = s.session_id })
      return
    end
  end

  local created = util.check(rex.call("session.create", {
    label = name,
    initial_windows = {
      { layout = rex.layout.block{ flavor = util.shell, options = { cwd = path } } },
    },
  }))
  -- 端末は 80×24 で作られ、移った時点で画面の大きさに変わる。zsh が最初のプロンプトを描く間と
  -- 直後の遅延読み込み（zsh-defer）の間に大きさが変わると、starship の式がそのまま出るので、
  -- 入力待ちになってから少し置いて移る
  local block = created.initial_windows[1].block_ids[1]
  rex.call("session.attach", { session_id = created.session_id })
  for _ = 1, 60 do
    local mode = rex.call(util.terminal .. ".input_mode",
      { session_id = created.session_id, block_id = block, args = {} })
    if mode and mode.canonical == false then break end
    rex.exec({ "/bin/sleep", "0.05" })
  end
  rex.exec({ "/bin/sleep", "0.3" })
  rex.client.queue("session.select", { session_id = created.session_id })
end

util.action{
  name  = "project_open",
  title = "ghq のリポジトリをセッションで開く",
  run   = function()
    local items, names = projects()
    local path = rex.ui.pick{ title = "プロジェクトを開く", items = items }
    if path == nil then return end
    open_session(names[path], path)
  end,
}

-- Rex の session.new は名前を自動で付ける（shy-valley など）ので、その代わりに使う
util.action{
  name  = "session_new_here",
  title = "今のペインのディレクトリでセッションを開く（名前はリポジトリ名）",
  run   = function(ctx)
    local dir = util.focused_cwd(ctx) or os.getenv("HOME")
    local r = rex.exec({ "/usr/bin/git", "-C", dir, "rev-parse", "--show-toplevel" })
    local top = r and r.ok and (r.stdout:gsub("%s+$", "")) or dir
    local _, names = projects()
    open_session(names[top] or top:match("([^/]+)/?$") or top, dir)
  end,
}
