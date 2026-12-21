-- ghq のリポジトリと .worktrees を選んで、そのディレクトリのセッションを開く（herdr-sessionizer に当たる。
-- herdr のワークスペースが Rex のセッション）。同じ名前のセッションがあれば、そこへ移る
-- （名前が重なるリポジトリは owner を付けて分ける。セッションの名前を変えると別物として開く）
local util = require("config.util")

local REPO_LIST = os.getenv("HOME") .. "/ghq/github.com/yoshihiko555/dotfiles/scripts/repo-list.sh"

local function tab_name(kind, label, path)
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

util.action{
  name  = "project_open",
  title = "ghq のリポジトリをセッションで開く",
  run   = function()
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
        local name = tab_name(kind, label, path)
        names[path], labels[path] = name, label
        count[name] = (count[name] or 0) + 1
      end
    end

    local path = rex.ui.pick{ title = "プロジェクトを開く", items = items }
    if path == nil then return end
    local name = names[path]
    if count[name] > 1 then name = long_name(labels[path]) end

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
    -- アプリは作成の通知を受けてから新しいセッションを読み込むので、少し待ってから移る
    rex.exec({ "/bin/sleep", "0.3" })
    rex.client.queue("session.select", { session_id = created.session_id })
  end,
}
