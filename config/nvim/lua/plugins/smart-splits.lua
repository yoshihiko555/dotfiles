-- smart-splits.nvim: Neovim ↔ tmux/herdr シームレスペイン移動/リサイズ
return {
  "smart-splits-nvim/smart-splits.nvim",
  -- v3 は mux 連携が別プラグインに分かれ、下の herdr 上書きが動かないため v2 に留める
  tag = "v2.1.1-final",
  lazy = false,
  config = function()
    -- マルチプレクサは指定せず、環境変数による自動判定（herdr → tmux → …）に任せる。
    -- default_amount は桁数の整数にする。Neovim のウィンドウにもそのまま渡るため、
    -- 割合を取る herdr の `pane resize --amount` には、渡る直前で換算する。
    require("smart-splits").setup({
      default_amount = 3,
    })
    if vim.env.HERDR_ENV ~= nil and vim.env.HERDR_ENV ~= "" then
      -- 1 桁 ≒ 0.004（幅246のタブでの実測。herdr-smart-move の HERDR_RESIZE_FINE と同じ定数）
      local herdr_mux = require("smart-splits.mux.herdr")
      local resize_pane = herdr_mux.resize_pane
      herdr_mux.resize_pane = function(direction, amount)
        return resize_pane(direction, amount * 0.004)
      end
    end

    -- Alt+h/j/k/l: ペイン移動（tmux の smart-splits.conf と連携）
    vim.keymap.set("n", "<A-h>", require("smart-splits").move_cursor_left, { desc = "左のペインへ" })
    vim.keymap.set("n", "<A-j>", require("smart-splits").move_cursor_down, { desc = "下のペインへ" })
    vim.keymap.set("n", "<A-k>", require("smart-splits").move_cursor_up, { desc = "上のペインへ" })
    vim.keymap.set("n", "<A-l>", require("smart-splits").move_cursor_right, { desc = "右のペインへ" })

    -- Alt+Shift+H/J/K/L: ペインリサイズ（tmux の smart-splits.conf と連携）
    vim.keymap.set("n", "<A-S-h>", require("smart-splits").resize_left, { desc = "左へ広げる" })
    vim.keymap.set("n", "<A-S-j>", require("smart-splits").resize_down, { desc = "下へ広げる" })
    vim.keymap.set("n", "<A-S-k>", require("smart-splits").resize_up, { desc = "上へ広げる" })
    vim.keymap.set("n", "<A-S-l>", require("smart-splits").resize_right, { desc = "右へ広げる" })
  end,
}
