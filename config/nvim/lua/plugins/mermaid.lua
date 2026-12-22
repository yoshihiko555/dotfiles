-- mermaid ブロックをバッファ内に Unicode art で展開する
-- 画像化には mmdc が要る。Unicode art は端末を選ばず追加の依存も無いため、こちらを使う
return {
  "searleser97/mermaid-nvim",
  ft = { "markdown" },
  keys = {
    { "<leader>mm", "<cmd>MermaidToggleAll<cr>", desc = "mermaid表示を一括切替", ft = "markdown" },
    { "<leader>mf", "<cmd>MermaidFloat<cr>", desc = "mermaidを拡大表示", ft = "markdown" },
  },
  init = function()
    local group = vim.api.nvim_create_augroup("mermaid-markdown", { clear = true })

    -- 既定の Comment の色では図が背景に溶けるので、文字を blue に上げて bg_dark を敷く
    -- （Ghostty の背景画像が図の下に見えるのも防ぐ）。行の幅は bin/mermaid-render が揃える。
    -- Comment 自体は変えない（他ファイルタイプのコメントまで変わるため）。
    local function set_diagram_hl()
      -- パレット API 経由で取るので style（moon/storm/night）を変えても追従する
      local ok, colors = pcall(function()
        return require("tokyonight.colors").setup()
      end)
      if ok and colors.blue then
        vim.api.nvim_set_hl(0, "MermaidDiagram", { fg = colors.blue, bg = colors.bg_dark })
      else
        -- tokyonight 以外に乗り換えたときは本文と同じ明るさに倒す（溶けるよりは濃い方が安全）
        vim.api.nvim_set_hl(0, "MermaidDiagram", { link = "Normal" })
      end
    end

    set_diagram_hl()
    vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_diagram_hl })

    vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
      group = group,
      callback = function(ev)
        if vim.bo[ev.buf].filetype ~= "markdown" then
          -- markdown 用ウィンドウに別ファイルを開いたときに設定が残らないようにする
          if vim.wo.winhighlight == "Comment:MermaidDiagram" then
            vim.wo.winhighlight = ""
          end
          return
        end
        -- 背の高い図は virtual lines が数十行になるため、行内スクロールを有効にする
        vim.opt_local.smoothscroll = true
        vim.wo.winhighlight = "Comment:MermaidDiagram"
      end,
    })
  end,
  opts = {
    -- termaid の解釈漏れを補うため bin/mermaid-render を通す（詳細はラッパー内のコメント）。
    -- termaid 本体は mise 管理（config/mise/config.toml の "pipx:termaid"）。
    cmd = { vim.fn.stdpath("config") .. "/bin/mermaid-render" },
    enabled = true,
    -- 拡大表示は全画面のほうが横に長い図を追いやすい
    preview_mode = "tab",
    on_error = "virtual_text",
    inline_render_delay_ms = 300,
  },
}
