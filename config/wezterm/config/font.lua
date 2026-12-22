local wezterm = require("wezterm")
local config = {}

-- 第2候補以降は fallback。グリフ不足の警告を防ぐために並べる
config.font = wezterm.font_with_fallback({
  { family = "UDEV Gothic 35NFLG", weight = "Bold" },
  "Hiragino Sans",        -- 日本語（UDEV Gothic に無い漢字・記号）
  "PingFang SC",          -- 簡体字
  "Apple SD Gothic Neo",  -- ハングル
  "Apple Symbols",        -- 数学記号・その他シンボル
  "Apple Color Emoji",    -- 絵文字
})
config.font_size = 15
config.use_ime = true
config.line_height = 1.2

return config
