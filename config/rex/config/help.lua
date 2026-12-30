-- キーの割り当てと説明を一緒に登録し、操作表（Ctrl+Q → i）の Rex の項目を作る。
-- 操作表の表示は herdr と同じ herdr-cheatsheet を使う
local M = {}

local MAX_KEYS = 4 -- 同じ説明のキーがこれより多ければ「最初〜最後」に縮める
local sections = {}

local function current()
  return sections[#sections]
end

function M.section(title, note)
  table.insert(sections, { title = title, note = note, rows = {} })
end

-- 表に載せるだけで割り当てない（Rex の既定のキー）。続けて同じ説明で呼ぶと 1 行にまとめる
function M.doc(desc, key)
  local rows = current().rows
  local last = rows[#rows]
  if last and last.desc == desc then
    table.insert(last.keys, key)
  else
    table.insert(rows, { desc = desc, keys = { key } })
  end
end

function M.bind(desc, key, action, args)
  M.doc(desc, key)
  rex.bind(key, action, args)
end

local function cell(text)
  return (text:gsub("|", "\\|"))
end

local function code(key)
  -- モード名（nav/ など）は節の見出しで分かるので落とす
  return "`" .. cell((key:gsub("^%a+/", ""):gsub(">", " → "))) .. "`"
end

local function key_cell(keys)
  if #keys > MAX_KEYS then return code(keys[1]) .. "〜" .. code(keys[#keys]) end
  local out = {}
  for _, key in ipairs(keys) do table.insert(out, code(key)) end
  return table.concat(out, " / ")
end

function M.markdown()
  local out = { "# Rex", "" }
  for _, s in ipairs(sections) do
    table.insert(out, "## " .. s.title)
    table.insert(out, "")
    if s.note then
      table.insert(out, s.note)
      table.insert(out, "")
    end
    table.insert(out, "| キー | 動作 |")
    table.insert(out, "|------|------|")
    for _, row in ipairs(s.rows) do
      table.insert(out, "| " .. key_cell(row.keys) .. " | " .. cell(row.desc) .. " |")
    end
    table.insert(out, "")
  end
  return table.concat(out, "\n")
end

return M
