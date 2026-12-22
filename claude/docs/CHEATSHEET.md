# スキルのチートシート

やりたいことから、使うスキルを探すための表。`prefix+i` の画面に「## 見出し」ごとに並ぶ。
対象は pstack・mattpocock-skills・自作スキル。表は上から順におすすめ。

「自動」が ○ のスキルは、話の流れから Claude も起動する。空欄のものは自分で打つ。
スキル名が折り返して読みにくいときは `Enter` で広げる。
起動時の hook が表を実際のスキルに合わせて更新する。仕組みと手直しの方法は [README](../README.md) を参照。

## どのスキルを使うか迷った

- 状況をそのまま伝えれば、合うスキルを教えてくれる。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 開発の流れに沿って選びたい | `/mattpocock-skills:ask-matt` |  | mattpocock-skills の案内役 |
| pstack の中から選びたい | `/pstack:poteto-help` |  | pstack の案内役。質問に答えるだけで作業は始めない |
| スキルを選ばず、まとめて任せたい | `/pstack:poteto-mode` |  | 目的と完了条件を渡すと手順ごと進める。subagent を多く使い、利用枠の消費が大きい |

## 動いているコードや仕組みを理解したい

- 「どう動くか」は `/pstack:how`、「なぜこの形か」は `/pstack:why`、両方を平易に知りたいなら `/pstack:teach`。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| どう動いているか知りたい | `/pstack:how` |  | 新しいコードをどこに置くべきかの相談にも使える |
| なぜこの設計・数値なのか知りたい | `/pstack:why` |  | 履歴や記録を根拠付きでたどる |
| 変更や仕組みをかみ砕いて教わりたい | `/pstack:teach` |  | `/pstack:how` と `/pstack:why` を合わせた説明。1 回で完結する |
| 動く図解で理解したい | `/explainer-html` | ○ | 困りごとと解決を対比する HTML を作る |
| 新しい分野を何回かに分けて学びたい | `/mattpocock-skills:teach` |  | 今のフォルダを学習用の作業場所にする。専用のフォルダで使う |

## Claude の返事が分かりにくい

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 直前の返事を平易に言い直してほしい | `/pstack:bro` |  | 専門用語を外して言い直す |
| 前提から説明し直してほしい | `/mattpocock-skills:wait-what` |  | 足りなかった文脈を補う |
| 話が通じているか確かめたい | `/pstack:in-your-own-words` |  | こちらの目的と困りごとを Claude の言葉で言わせる。着手前に使う |

## 作業を思い出したい・状況を把握したい

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 席を外した間に何が進んだか知りたい | `/pstack:ketchup` |  | この会話の中だけが対象。自分の判断待ちも並ぶ |
| 前にどこまでやったか思い出したい | `/pstack:recall` |  | 複数の会話をまたいで作業状況を復元する |
| 進んだ内容を動画で見たい | `/pstack:ketchup-video` |  | 字幕付きの短いスライド動画。作るのに時間がかかる |

## 計画やアイデアを詰めたい

- リポジトリの中なら `/mattpocock-skills:grill-with-docs`、コード以外の相談なら `/mattpocock-skills:grill-me`。
- 質問に答えるのが面倒なら `/premortem`。一方的に穴を挙げてくれる。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 質問されながら設計を固めたい | `/mattpocock-skills:grill-with-docs` |  | 決めたことが ADR と用語集に残る |
| コード以外の計画を質問で固めたい | `/mattpocock-skills:grill-me` |  | 何も保存しない |
| 「この計画を grill して」と話しかけたい | `/mattpocock-skills:grilling` | ○ | 上の 2 つの本体。普段は上の 2 つを使う |
| 実行前に計画の穴を挙げてほしい | `/premortem` | ○ | 失敗した前提で経緯を語らせる。反対意見を最強の形にするモードもある |
| 自分では答えられず、人に聞きたい | `/mattpocock-skills:to-questionnaire` |  | 相手に渡す質問票を作る |
| 依頼文をもっと良くしたい | `/pstack:sharpen` |  | 範囲を広げずに深くする。依頼文を返すだけで実行はしない |
| 作りたいものを専門用語で説明したい | `/pstack:reframe` |  | 近い分野の用語も教えてくれる |

## 調べたい・どれにするか決めたい

- 決めるのが目的なら `/decision-brief`、記録を残すのが目的なら `/mattpocock-skills:research`。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| どれを選ぶか決めたい | `/decision-brief` | ○ | 判断を分ける点だけを調べ、1 画面にまとめる |
| 一次情報を調べて記録に残したい | `/mattpocock-skills:research` | ○ | 裏で調べ、出典付きの md をリポジトリに置く |

## 仕様にして、チケットに分けたい

- 流れは `/mattpocock-skills:grill-with-docs` → `/mattpocock-skills:to-spec` → `/mattpocock-skills:to-tickets` → `/mattpocock-skills:implement`。`/mattpocock-skills:to-tickets` までは同じ会話で続ける。
- 初めて使うリポジトリでは、先に `/mattpocock-skills:setup-matt-pocock-skills` を 1 回実行する。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 話した内容を仕様書にしたい | `/mattpocock-skills:to-spec` |  | 追加の質問はせず、issue トラッカーに登録する |
| 仕様を作業単位に分けたい | `/mattpocock-skills:to-tickets` |  | 依存関係付きのチケットにする |
| 1 回の会話に収まらない大きな構想がある | `/mattpocock-skills:wayfinder` |  | 決めることを地図にして 1 つずつ解く。見通しが立ったら `/mattpocock-skills:to-spec` に進む |
| 届いた issue や PR を仕分けたい | `/mattpocock-skills:triage` |  | 自分以外が作ったものが対象。`/mattpocock-skills:to-tickets` で作ったものには使わない |
| 後でやることを Notion に残したい | `/notion-task` | ○ | 会話の内容をタスクにする |

## 設計を考えたい・試したい

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| コードを書く前に型と構造を決めたい | `/pstack:architect` |  | 決めたあとの実装にも付き合う |
| 動くもので設計を確かめたい | `/mattpocock-skills:prototype` | ○ | 使い捨ての試作。UI は複数案を切り替えて見られる |
| モジュールの切り方を相談したい | `/mattpocock-skills:codebase-design` | ○ | 小さい入口に多くの機能を隠す設計の考え方 |
| 用語や概念を整理したい | `/mattpocock-skills:domain-modeling` | ○ | 用語集と ADR を保つ。このリポジトリの ADR は `/decision-log` で書く |
| 複数の案を作らせて良いとこ取りしたい | `/pstack:arena` |  | 同じ依頼を並列で解かせて 1 つにまとめる |

## 実装を任せたい

- 小さな変更はスキルなしで頼めばよい。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 仕様やチケットを 1 つ実装したい | `/mattpocock-skills:implement` |  | テスト駆動で作り、レビューまで行う。チケットごとに会話を新しくする |
| 仕様をまるごと実装したい | `/mattpocock-skills:implement-spec` |  | `/mattpocock-skills:to-spec` と `/mattpocock-skills:to-tickets` の結果を subagent で並列に進める |
| テストから先に書いて進めたい | `/mattpocock-skills:tdd` | ○ | 機能追加にもバグ修正にも使える |
| バグを再現するテストから直したい | `/pstack:tdd` |  | 手元で軽く動かせるテストがあるとき向け |
| 大規模な移行や横断的な変更をしたい | `/pstack:figure-it-out` |  | 進め方から設計し、判断を記録しながら進める |
| 作業を分担して並列に進めたい | `/pstack:swarm` |  | 分担した結果を 1 本の報告にまとめる。`/pstack:arena` は同じ依頼を競わせる |
| 任せた作業の判断を後で見返したい | `/pstack:show-me-your-work` |  | 判断と根拠を TSV に残す |
| TypeScript を書く・直す | `/pstack:typescript-best-practices` |  | TypeScript の指針を読み込ませる |
| Grok Bot を起動する画面を作りたい | `/pstack:make-bot-ui` |  | Cursor の Automations が前提で、Claude Code では使えない手順がある |

## バグや遅さの原因を突き止めたい

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 原因が分からないバグを追いたい | `/mattpocock-skills:diagnosing-bugs` | ○ | 再現手順を作ってから仮説を立てる。性能劣化にも使える |
| 計測した数値が信用できるか確かめたい | `/pstack:benchmark-checklist` |  | 速くなった・遅くなったと報告する前に使う |

## 変更をレビューしたい

- 単純なバグ探しは、組み込みの `code-review` が向く。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 規約と仕様に合っているか見たい | `/mattpocock-skills:code-review` | ○ | 組み込みと同じ名前なので、接頭辞まで打つ |
| 徹底的に粗探しさせたい | `/pstack:interrogate` |  | 複数の視点で壊しにかかり、実行で裏付けた指摘だけ残す。設計にも使える |
| 他の場所を壊さないか確かめたい | `/pstack:blast-radius` |  | 差分の外への影響を調べ、安全の根拠を実行して示す |
| 危ないところがないか見たい | `/security-audit` | ○ | 差分だけでも既存コード全体でも見られる |

## コミット・PR・記録を残したい

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| コミットしたい | `/commit` | ○ | 会話の内容を踏まえてメッセージを書く |
| 設計の判断を ADR に残したい | `/decision-log` | ○ | コミットの直前に使う |
| PR の本文を書きたい | `/mattpocock-skills:pr` | ○ | 変更前後の証拠と図を入れる |

## コードやドキュメントを掃除したい

- `/dead-code-audit`・`/test-audit`・`/doc-drift` は報告だけで、ファイルは変えない。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 使っていないコードを洗い出したい | `/dead-code-audit` | ○ | 安全に消せるものと判断が要るものに分ける |
| テストの過不足を見たい | `/test-audit` | ○ | 何も確かめていないテストや壊れやすいテストも見つける |
| ドキュメントが古くないか見たい | `/doc-drift` | ○ | 手順やパスを実装と照らし合わせる |
| コメントや文書のノイズを減らしたい | `/context-prune` |  | 分類と承認を経て直し、コミットまで行う。迷うものは残す |
| 不要なコメントを一気に消したい | `/pstack:no-comments` |  | 迷ったら消す方針。今の差分が対象 |
| 構造を良くする場所を見つけたい | `/mattpocock-skills:improve-codebase-architecture` |  | 候補を HTML で見せ、選んだものを質問で詰める |

## 文章を書きたい・直したい

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 日本語を自然に直したい | `/yomiyasu` | ○ | 名前を出して頼んだときだけ動く |
| AI っぽい言い回しを消したい | `/pstack:unslop` |  | 英語の文章向け。日本語は `/yomiyasu` を使う |
| 技術文書を基準に沿って書きたい | `/pstack:technical-writing` |  | README・RFC・PR の説明など。英語の文体の規則が中心 |

## 別の会話や別の AI に引き継ぎたい

- 同じ環境で続けるだけなら、組み込みの `clear` か `compact` で足りる。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| Codex や別の Claude に渡したい | `/agent-relay` | ○ | herdr のペインを用意して送るところまで行う。並列の依頼もできる |
| 引き継ぎのメモだけ作りたい | `/mattpocock-skills:handoff` |  | 別のツール・別のフォルダ・他の人に渡すとき向け |
| herdr のペインやタブを操作させたい | `/herdr` | ○ | herdr の中でだけ動く |

## 動作確認を自動化したい

- 普通のアプリなら `/pstack:create-verification-skill`。形式検証は、並行処理などテストで届きにくい所に使う。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| アプリを実際に操作して確かめさせたい | `/pstack:create-verification-skill` |  | リポジトリ専用の検証スキルを作る |
| 作った検証スキルが古くなった | `/pstack:maintain-verification-skill` |  | 今のアプリに合わせて直す |
| 競合や状態遷移を厳密に確かめたい | `/pstack:create-formal-verification-skill` |  | 形式検証のスキルを作る |
| 形式検証をコードの変更に合わせたい | `/pstack:maintain-formal-verification-skill` |  | 失敗がずれなのかバグなのかも切り分ける |
| TLA+ や Lean の証明を図で見たい | `/pstack:statechart` |  | Mermaid の図にする |

## ブラウザ・デザインの作業をしたい

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| Web サイトを操作・撮影させたい | `/agent-browser` | ○ | 入力・クリック・データ取得もできる |
| ブラウザで選んだ要素を直したい | `/ui-context` | ○ | 拡張 ui-context で書き出した要素を読み込む |
| ロゴやアイコンを作りたい | `/logo-design` | ○ | 複数案の画像から選び、SVG と PNG にする |

## 同じミスを繰り返させたくない

- 今の会話を振り返るなら `/mattpocock-skills:retro`。同じミスが何度も出ているなら `/pstack:correct`。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 作業を振り返って環境を改善したい | `/mattpocock-skills:retro` |  | 自動チェック・規約・指示の改善案を出す。会話を消す前に使う |
| 何度も出るミスを仕組みで防ぎたい | `/pstack:correct` |  | 構造・型・lint・テストの順に試し、文書は最後にする |
| 学んだことを既存のスキルに反映したい | `/pstack:reflect` |  | 今の会話から拾い、スキルの編集案にする |

## スキルや AI の設定を整えたい

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| スキルや CLAUDE.md を採点したい | `/config-analyze` | ○ | ファイル 1 つが対象。結果は ANALYSIS.md に出る |
| 採点結果をもとに直したい | `/config-tune` | ○ | 先に `/config-analyze` を実行する |
| スキルや AGENTS.md の書き方を知りたい | `/mattpocock-skills:writing-for-agents` | ○ | 書き方の原則集 |
| リポジトリの AI 設定を棚卸ししたい | `/agent-assets-audit` | ○ | 参照切れ・重複・広すぎる権限を見つける |
| 指示文を lint やテストに置き換えたい | `/pstack:no-prose` |  | 残す文章も、消して試して効果を確かめる |
| 自分の作業スタイルをスキルにしたい | `/pstack:automate-me` |  | 過去の会話から下書きを作る |

## Mac や手持ちの資産を整理したい

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| ディスクの空きを増やしたい | `/storage-clean` | ○ | 判断が要るものは承認を取ってから消す |
| AI 資産を月次で棚卸ししたい | `/ai-inventory` | ○ | Notion の台帳と突き合わせる。削除はしない |
| Artifacts を同期・整理したい | `/artifact-sync` | ○ | Web で作ったものや消したものも取り込む |

## スキル集の初期設定をしたい

- mattpocock-skills を設定済みのリポジトリ: hermes-managements（GitHub Issues、2026-07-18）。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| mattpocock-skills を初めて使う | `/mattpocock-skills:setup-matt-pocock-skills` |  | リポジトリごとに 1 回。issue の置き場所やラベルを決める |
| pstack が使うモデルを変えたい | `/pstack:setup-pstack` | ○ | 役割ごとのモデルと推論の深さを決める。未設定なら既定のモデルで動く |
| 人にしかできない手順を案内してほしい | `/mattpocock-skills:wizard` | ○ | 外部サービスの設定や鍵の登録を、対話式のスクリプトにする |

## 作業の原則を 1 つ効かせたい

- 普段は打たなくてよい。`/pstack:poteto-mode` が必要なものを読む。「prove it works を適用して」と名前で頼むこともできる。

| こんなとき | 使うもの | 自動 | 補足 |
|---|---|---|---|
| 完了の前に実物で確かめさせたい | `/pstack:principle-prove-it-works` |  | ビルドが通っただけで終わらせない |
| 対症療法をやめさせたい | `/pstack:principle-fix-root-causes` |  | 最初におかしくなった所を直す |
| 直しても直しても失敗する | `/pstack:principle-attack-the-premise` |  | 共通の前提を疑って直接確かめる |
| 数値をうのみにさせたくない | `/pstack:principle-explain-the-number` |  | 何がその数値を決めているかを突き止める |
| 作りすぎを抑えたい | `/pstack:principle-laziness-protocol` |  | 最小の変更と削除を優先する |
| 足す前に減らしたい | `/pstack:principle-subtract-before-you-add` |  | 不要なものを消してから作る |
| 追いにくいコードを読みやすくしたい | `/pstack:principle-minimize-reader-load` |  | 層と隠れた状態を減らす |
| 古い API を残さず移行したい | `/pstack:principle-migrate-callers-then-delete-legacy-apis` |  | 呼び出し側の移行と削除を同時に行う |
| データ構造から考えさせたい | `/pstack:principle-foundational-thinking` |  | 処理を書く前に型と構造を決める |
| 状態や分岐が多い処理を整理したい | `/pstack:principle-model-the-domain` |  | 概念をそのまま型や構造にする |
| 不正な状態を型で防ぎたい | `/pstack:principle-type-system-discipline` |  | 外からのデータは入口で検証する |
| 検証やエラー処理の置き場所を決めたい | `/pstack:principle-boundary-discipline` |  | 境界に集め、内側は信頼する |
| 既存の設計に新しい要件を入れたい | `/pstack:principle-redesign-from-first-principles` |  | 継ぎ足さず、最初からあった前提で考え直す |
| 前例のない UI や設計を決めたい | `/pstack:principle-exhaust-the-design-space` |  | 2〜3 案を作って見比べる |
| 使い心地と作りやすさで迷っている | `/pstack:principle-experience-first` |  | 使う人の体験を優先する |
| 壊れにくいテストを書かせたい | `/pstack:principle-test-behavior-not-implementation` |  | 内部の作りではなく振る舞いを確かめる |
| 大きな作業を小さく区切らせたい | `/pstack:principle-sequence-verifiable-units` |  | 1 つずつ確かめてから次へ進む |
| 移行の途中で寄り道させたくない | `/pstack:principle-outcome-oriented-execution` |  | 最終形に向かい、つなぎのコードを作らない |
| 手作業をスクリプトにさせたい | `/pstack:principle-build-the-lever` |  | 作業や確認をする道具を先に作る |
| 同じ指示を何度も書いている | `/pstack:principle-encode-lessons-in-structure` |  | 文章ではなく lint やチェックにする |
| いちいち確認で止まらせたくない | `/pstack:principle-never-block-on-the-human` |  | 元に戻せる作業は聞かずに進める |
| 会話が長くなってきた | `/pstack:principle-guard-the-context-window` |  | 大きな出力は subagent に任せる |
| 再実行しても壊れない処理にしたい | `/pstack:principle-make-operations-idempotent` |  | 途中で落ちても同じ結果に落ち着かせる |
| 並列の処理が同じファイルを触る | `/pstack:principle-separate-before-serializing-shared-state` |  | まず共有をなくし、順番待ちは最後の手段にする |
