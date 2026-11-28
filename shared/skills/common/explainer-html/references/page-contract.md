# ページの書き方の決まり（共通部品 v1）

共通部品（`guide.css`・`guide.js`）の正本は homebase のリポジトリの `web/public/shared/explainer/v1/` にあり、homebase の常駐が次の URL で配る。決まりの正本は `guide.js` の先頭のコメントで、この文書はその写しに書き方の例を足したもの。食い違ったら `guide.js` が正しい。

- `http://127.0.0.1:47380/shared/explainer/v1/guide.css`
- `http://127.0.0.1:47380/shared/explainer/v1/guide.js`

動く例は `assets/template.html`。新しいページは、これを写して書き換える。

## ページに書くもの

ページに書くのは次の 5 つだけ。ヘッダー・ナビ・カード・右の欄・読み上げ・キー操作は共通部品が作るので、ページに写さない。

1. `<head>` に `<title>` と、`guide.css` の `<link>`
2. `<p id="guideFallback" hidden …>`（共通部品を読めないときの案内。`guide.js` の `<script>` の `onerror` が表示する）
3. `<svg id="sceneSvg" viewBox="0 0 960 540" style="display: none">` と、その中のシーンの図
4. `<script>` に `const GUIDE`・`const CHAPTERS`・`const SCENES` と、体験ボタンの処理
5. 最後に `guide.js` の `<script src=… onerror=…>`（データより後ろに置く）

## 図（SVG）

- シーンごとに `<g id="sc-…" class="scene-layer hidden">` を 1 つ作る。
- その中に `<g class="phase-before">` と `<g class="phase-after pop-in">` を置く。Before と After の両方に出すもの（登場人物の箱など）は、どちらの外にも置ける。
- 右の欄のカードから光らせたい要素には `id` を付ける。`id` はページの中で重ならないようにする（`f<シーン>-<名前>` の形にすると重ならない）。
- `<defs>`・方眼・通知は書かない。共通部品が足す。足されるものは次のとおり。
  - 矢印の先: `marker-end="url(#arr-blue)"`。色は `blue`・`amber`・`emerald`・`rose`・`purple`
  - 光: `filter="url(#glow)"`
- 使える class: `dash-flow`（流れる破線）、`pulse-warn`（点滅）、`shake`（揺れ）、`pop-in`（現れる動き）、`hidden`（隠す）
- 等幅の文字は `font-family="monospace"` の `<text>` に書く。連続する空白がそのまま残る。

## データ

```js
const GUIDE = {
  badge: "EXPLAINER",          // ヘッダーの左のバッジ
  heading: "題 — 副題",         // ヘッダーの見出し
  // 以下は任意。右の欄の題を変えるときだけ書く
  // panelTitle, refsTitle, commandsTitle, questionsTitle, questionsHint
};

const CHAPTERS = [
  { id: 0, tab: "0. 導入", full: "導入: 何の話か" },   // tab は上段のタブ、full は見出し
];

const SCENES = [
  {
    chapterId: 0,            // CHAPTERS の id
    subIndex: "0-1",         // 画面に出る番号
    short: "0-1 なぜ要る",    // 下段のボタンの文字
    svgId: "sc-0-1",         // 図の <g> の id
    title: "…",              // 1 シーン 1 メッセージ
    problem: "…",            // 💥 いまの困りごと（Before）
    solution: "…",           // 💡 解決するためにやること（After）
    term: "…",               // 🧩 つまり、これは何？
    note: "…",               // 📌 ここがポイント
    narrationBefore: "…",    // 読み上げの前半（困りごと）
    narrationAfter: "…",     // 読み上げの後半（解決）
    refs: [{ code: "…", desc: "…", focus: ["図の id"] }],      // コード・設定のどこが効くか
    commands: [{ code: "…", desc: "…", focus: ["図の id"] }],  // コマンドの意味
    questions: [{ q: "…", intent: "…" }],                      // ここで確かめたいこと
    action: "名前",          // 任意。体験ボタンを出すシーンの印（renderSceneActions で見分ける）
  },
];
```

- `refs`・`commands`・`questions` は、題材に合わないなら空にしてよい。どのシーンでも空の欄は、右の欄から消える。
- `focus` が Before の要素だけを指していれば Before に、After の要素だけなら After に、カードへ乗せたときに図が切り替わる。Before の図を説明するカード（失敗するコマンドなど）は、Before の要素を指す。

## 体験ボタン（任意）

```js
const demoState = { on: false };

function renderSceneActions(sc) {       // After のときに呼ばれる。ボタンを足す
  if (sc.action !== "名前") return;
  addActionButton(demoState.on ? "↩ 戻す" : "▶ 試す", "warn", () => {
    clearDemoTimers();                  // トグルでは、途中の処理を先に止める
    demoState.on = !demoState.on;
    updateView();                       // 図の中の文字・矢印・状態を、同じ状態にそろえて変える
    renderExtraActions();               // ボタンの文字を描き直す
    showToast("…");
  });
}
function onBeforePhase() { /* Before に切り替えたときの片付け */ }
function resetDemos() { /* シーンを替えたときに、体験の状態を初めに戻す */ }
```

- 使える道具: `addActionButton(文字, class, 処理)`（class は `""`・`"warn"`・`"danger"`・`"active"`）、`showToast(文字)`、`later(処理, ミリ秒)`、`clearDemoTimers()`、`replayPopIn(要素)`、`renderExtraActions()`、`currentIdx`、`currentPhase`
- 共通部品と同じ名前の関数・変数を、ページで定義しない。`let`・`const` は読み込み時のエラーになり、関数は黙って上書きされる。`scripts/check-page.mjs` が、配られている `guide.js` と照らして見つける。
- 遅れて起きる動きは `setTimeout` ではなく `later` で書く。シーンや Before / After を替えたときに、共通部品が止める。
- ボタンを押したときに始めたい動きは、`repeatCount="indefinite"` の `animateMotion` を隠しておいて出すのではなく、`begin="indefinite" fill="freeze"` にして `beginElement()` で始める（隠していたものを出すだけだと、途中から動いて見える）。
