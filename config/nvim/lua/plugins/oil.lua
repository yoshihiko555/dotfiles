-- 試用中。ディレクトリをバッファとして編集する（行を書き換えて :w でリネーム・削除・作成）
return {
  "stevearc/oil.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  cmd = "Oil",
  keys = {
    { "-", "<cmd>Oil<cr>", desc = "親ディレクトリを Oil で開く" },
  },
  opts = {
    -- `nvim .` などディレクトリを開いたときは、これまでどおり neo-tree に任せる
    default_file_explorer = false,
    -- 消したファイルは完全に消さず、Mac のごみ箱（~/.Trash）に送る
    delete_to_trash = true,
    view_options = {
      show_hidden = true,
    },
  },
}
