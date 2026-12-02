# ADR-20261203-0014: 文書・設定ファイルの LSP も Nix で入れ、整形は LSP にさせない

- ステータス: 採用
- 決定日: 2026-12-03
- 関連: [ADR-20260925-0005](ADR-20260925-0005-lsp-via-nix.md)（LSP サーバーを Nix の共通層に置く。その「決定」1 の対象サーバーを、この ADR で広げる）、
  [ADR-20260924-0004](ADR-20260924-0004-formatters-linters-via-nix.md)（フォーマッタ・リンタの基準版を Nix に集約。整形の担当はこちらのまま）

## 背景

ADR-20260925-0005 で Nix から入れる LSP は、gopls / lua-language-server / nixd / pyright / typescript-language-server の 5 つだった。
Markdown・JSON・YAML・TOML には LSP が無く、Neovim で設定ファイルを書き換えても、キーの誤りや補完は得られなかった。

Neovim で開くファイルは文書と設定ファイルが中心になっている。
2026-12-03 に MacBook の Neovim の「最近開いたファイル」100 件を数えると、Markdown 38・YAML 11・TOML 6・JSON 2 で、計 57 件だった（この ADR の検証で開いたファイルも含む）。

整形は conform.nvim が担当し、Markdown・JSON は prettier、YAML・TOML は dotfiles の中では treefmt で整える（ADR-20260924-0004）。
conform は、対応する整形ツールが使えないときに LSP の整形に頼る設定になっている。
prettier は MacBook にだけ入っていて、hermes・WSL には入っていない（ADR-20260924-0004「影響」）。
追加する LSP に整形の機能が残っていると、hermes・WSL では JSON などの整形が LSP 流に切り替わり、ホストによって整形の結果が変わる。

## 選択肢

### A. 追加しない（不採用）

- Nix のパッケージもホストの容量も増えない
- 設定ファイルの誤りに、保存して動かすまで気づけないままになる

### B. MacBook のホスト固有の設定（`hosts/macbook/`）にだけ入れる（不採用）

- hermes・WSL の容量は増えない
- 同じ設定ファイルを開いても、診断が出るホストと出ないホストに分かれる。
  hermes の Neovim でも使うため共通層に置くとした、ADR-20260925-0005 の「決定」1 の考えと食い違う

### C. 共通層に入れる（採用）

- 3 台とも同じ版の LSP が同じように動く
- 3 台とも容量が増える（「影響」を参照）

## 決定

**文書・設定ファイル（Markdown / JSON / YAML / TOML）の LSP も Nix で入れて Neovim で起動し、整形は LSP にさせない。**

1. marksman（Markdown）・vscode-langservers-extracted（JSON）・yaml-language-server（YAML）を共通層に足す。
   ADR-20260925-0005 の「決定」1 の対象に、この 3 つを加える
2. TOML の taplo は、MacBook のホスト固有の設定（`hosts/macbook/`）に別の用途で入っているものを使い、共通層には足さない。
   hermes・WSL では TOML の LSP は動かない。
   taplo はこの ADR で新しく入れるものではなく、置き場所は Nix の層の規則（[config/nix ADR-20260801-0004](../../config/nix/docs/adr/ADR-20260801-0004-module-layer-design.md) の規則 3「2 台以上で使い始めたら共通層へ昇格」）に従う。
   選択肢 B を採らなかったのは新しく入れる 3 つの置き場所の話で、すでにあるパッケージの置き場所はこの規則で決める
3. 文書・設定ファイル向けの LSP には整形をさせない。保存時の整形は ADR-20260924-0004 で決めた整形ツールのままにする
4. JSON・YAML のスキーマは SchemaStore のカタログから渡し、ファイルの場所で当てはめる

## 検証

2026-12-02〜03 に MacBook で、`nxs` で反映したあとに確かめた。

- 4 つの LSP が Markdown・YAML・JSON・TOML のファイルにつながり、どれも整形の機能を持たない。保存時の整形ツールは変わらない
- GitHub Actions のワークフローと `.claude/settings.json` に誤ったキーや値を入れると、スキーマ違反の警告が出る
- `task nix-check` が通る
- `nix eval` で hermes と WSL の構成を評価でき、WSL のパッケージに追加した 3 つが含まれる（taplo は含まれない）

## 影響

- MacBook では約 130MiB 増えた。marksman が .NET の実行環境（76.6MiB）を必要とするため（2026-12-02、`nxd` で確認）。
  hermes・WSL の増分は未確認（もともと入っているパッケージによって変わる）
- このリポジトリには同じ名前の `DECISIONS.md`・`ROADMAP.md` が複数あり、それらへのリンクに marksman が「Ambiguous link」の警告を出す。
  2026-12-02 に MacBook で Markdown 30 件を抜き出して調べると（marksman 2026-02-08）、2 ファイルで 7 件だった
- スキーマはファイルの場所で当てはめるため、dotfiles の `claude/settings.json` は対象にならない（`.claude/` の下にあるファイルだけが対象）

## 決定しないこと

- taplo を共通層に移すか: hermes か WSL で TOML を編集する場面が出て、診断が欲しくなったときに決める
- marksman の「Ambiguous link」の警告を抑えるか: 警告が編集の邪魔になったときに決める
- dotfiles の `claude/settings.json` にもスキーマを当てるか: このファイルを Neovim で直接編集する機会が増えたときに決める
