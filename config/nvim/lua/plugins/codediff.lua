return {
  "esmuellert/codediff.nvim",
  cmd = "CodeDiff",
  keys = {
    { "<leader>gh", "<cmd>CodeDiff history %<cr>", desc = "ファイルの履歴を表示" },
    -- 範囲を渡すため <cmd> ではなく : で呼ぶ
    { "<leader>gh", ":CodeDiff history<cr>", mode = "x", desc = "選択行の履歴を表示" },
  },
  opts = {
    diff = {
      layout = "side-by-side",
      jump_to_first_change = true,
    },
  },
}
