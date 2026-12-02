# ADR-20260303-0008: Mermaid対応ブラウザプレビューにselimacerbas/markdown-preview.nvimを採用

- ステータス: 廃止（2026-12-02）
- 決定日: 2026-03-03
- フェーズ: 2

## 背景

Mermaid図やLaTeX数式を含むMarkdownの完全なプレビューを行うため、ブラウザベースのプレビュープラグインを選定する。
render-markdown.nvimはバッファ内テキスト装飾に特化しており、Mermaid等の図表レンダリングには対応していない。

## 決定

**selimacerbas/markdown-preview.nvim** を採用する。

理由:
- npm不要（Pure Luaサーバー + CDN経由のブラウザ側ライブラリ）で依存が軽い
- Mermaidが自動で対話的SVGとして描画される（ズーム/パン可能）
- ブラウザベースのためWezTermのSixel制限に影響されない
- SSE（Server-Sent Events）によるリアルタイム更新でポーリング不要
- 活発にメンテナンスされている（2026年2月 v1.4.0リリース）
- render-markdown.nvimと役割が明確に分離し共存可能

設定:
- `ft = { "markdown", "mermaid" }` で遅延読み込み
- `<leader>mp` でプレビュー開始、`<leader>mP` で停止
- スクロール同期有効、debounce 300ms

## 選択肢

- **iamcco/markdown-preview.nvim**: 最多実績（7.7k stars）だがnpm必須・メンテ不安定（2023年10月以降作者応答なし）
- **3rd/diagram.nvim**: エディタ内にMermaid図を描画できるが、image.nvimのWezTerm Sixel対応が非公式で描画不安定のリスク
- **kevalin/mermaid.nvim**: Mermaid専用ブラウザプレビュー。2026年1月新規で採用実績が少ない
- **peek.nvim**: 2024年3月以降メンテナンス停止

## 影響

- ブラウザを開く外部動作が発生する（エディタ完結ではない）
- live-server.nvimが依存として追加される（Pure Lua、追加インストール不要）
- Mermaid以外にもKaTeX数式・シンタックスハイライト・Iconifyアイコンがブラウザ上で利用可能
- 将来Kitty/Ghosttyに移行した場合、diagram.nvimでエディタ内描画に切り替える選択肢も残る
