local wezterm = require("wezterm")

-- ウィンドウの見た目設定（背景・透過・装飾）
local M = {}

M.window_decorations = "RESIZE"
M.adjust_window_size_when_changing_font_size = false
M.window_background_opacity = 0.7
M.macos_window_background_blur = 20

M.background = {
  {
    source = {
      File = wezterm.home_dir .. "/.config/wezterm/background.jpg"
    },
    hsb = {
      brightness = 0.2,
    }
  }
}

return M
