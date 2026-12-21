-- Ghostty（config/ghostty/config）の見た目を Rex に当てる。
-- Rex の見た目は init.lua では設定できず（rex.set は 1.0.1 では Program Resume 専用）、アプリ側に保存される。
-- 新しい Mac で Rex を入れたら、コマンドパレットからこのアクションを 1 回実行する
local GHOSTTY_THEME = "/Applications/Ghostty.app/Contents/Resources/ghostty/themes/TokyoNight Moon"

local SETTINGS = {
  { "interface.appearance.scheme", "dark" },
  { "terminal.typography.font", "UDEV Gothic 35NFLG" },
  { "terminal.typography.style", "Bold" },
  { "terminal.typography.size", 15 },
  { "terminal.typography.line_height", 20 },
  { "terminal.advanced_fonts.fallback_fonts", "Hiragino Sans, PingFang SC, Apple SD Gothic Neo, Apple Symbols, Apple Color Emoji" },
  { "terminal.colors.display_p3", true },
  { "interface.pane_padding.horizontal", 10 },
  { "terminal.cursor.blink", "off" },
  { "terminal.keyboard.option", "sends_alt" },
  -- Ctrl+Q の後に押せるキーを出す（herdr のチートシートの代わり）
  { "terminal.keyboard.sequence_hints", true },
  -- herdr と同じく左にサイドバー
  { "interface.toolbar.layout", "left" },
  -- herdr と同じくアクティブなペインの縁を ui.accent #82aaff で示す
  { "interface.active_panes.active_border", true },
  { "interface.active_panes.active_border_color", "blue" },
}

rex.action{
  name  = "apply_appearance",
  title = "Ghostty の見た目を当てる",
  run   = function()
    rex.client.queue("client.theme.import", { path = GHOSTTY_THEME })
    for _, s in ipairs(SETTINGS) do
      rex.client.queue("client.setting." .. s[1], { value = s[2] })
    end
  end,
}
