#!/usr/bin/env node
// 図解ガイドのページ（explainer の HTML）が、共通部品の決まりを守っているかを調べる。
// 使い方: node check-page.mjs <ページ.html>
// 終了コード: 問題があれば 1、注意だけなら 0。ブラウザは使わない（図のはみ出しや動きは、開いて見る）

import { readFileSync } from "node:fs";
import vm from "node:vm";

const PARTS_BASE = "http://127.0.0.1:47380/shared/explainer/v1/";
const SCENE_TEXT_FIELDS = ["subIndex", "short", "svgId", "title", "problem", "solution", "term", "note", "narrationBefore", "narrationAfter"];
// 共通部品（guide.js）が定義している名前。ページで同じ名前を定義すると、読み込み時のエラーか、黙った上書きになる。
// 検査のたびに、配られている guide.js から読み取る。読めないとき（homebase が止まっている、sandbox が通信を止めている）だけ、
// 下の控えを使う。控えは古いことがあるので、そのときは注意を出す
const RESERVED_FALLBACK = new Set(
  `addActionButton applySpotlight autoTimer btnAuto btnNext btnPhaseAfter btnPhaseBefore btnPrev btnVoice buildGuideLayout
  buildLinkCards buildNavRibbon cardProblem cardSolution clearDemoTimers clearSpotlight connectVoicevox currentAudio currentIdx
  currentPhase demoTimers elChapterRef elChapterTabs elCmdList elCounter elExtraActions elGuideTitle elNote elProblem elQList
  elRefList elSolution elSubsceneRow elTerm elTitle endSpotlightPreview fetchVoicevoxBlob getChapter getSpeakerId goTo
  GUIDE_LABELS GUIDE_MARKUP GUIDE_SVG_DEFS GUIDE_SVG_TOAST hideToast hoverPrevPhase initVoicevox isAutoPlaying jaVoices later
  manualPhaseLock onSpeechComplete phaseTimer pinnedCard playAudioPromise populateWebSpeechVoices rateSelect rememberFocus
  render renderExtraActions replayPopIn restoreFocusLater scheduleAutoIfNoVoice SCROLL_HINT_MARGIN_PX SCROLL_HINT_SELECTORS
  setPhase setPinnedCard showToast speakScene speakTextListWebSpeech speakWithVoicevox speakWithWebSpeech speechToken stopAuto
  stopSpeech toastTimer togglePinnedCard updateScrollHints voiceOn voiceSelect VOICEVOX_MAX_TRIES VOICEVOX_RETRY_MS VOICEVOX_URL
  voicevoxCache voicevoxInFlight voicevoxReady voicevoxSpeakers`.split(/\s+/),
);

const path = process.argv[2];
if (!path) {
  console.error("使い方: node check-page.mjs <ページ.html>");
  process.exit(2);
}
const html = readFileSync(path, "utf8");
const errors = [];
const warnings = [];

// 行の先頭にある function / const / let / var の名前（＝スクリプトのいちばん外側で定義した名前）
function topLevelNames(source) {
  return new Set([...source.matchAll(/^(?:async\s+)?(?:function\s+|const\s+|let\s+|var\s+)([A-Za-z0-9_$]+)/gm)].map((m) => m[1]));
}

async function loadReserved() {
  try {
    const res = await fetch(`${PARTS_BASE}guide.js`, { signal: AbortSignal.timeout(3000) });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const names = topLevelNames(await res.text());
    if (names.size < 10) throw new Error("名前を読み取れない");
    return names;
  } catch (e) {
    warnings.push(`配られている guide.js を読めなかった（${e.message}）。共通部品と重なる名前は、スキルに控えた一覧で調べた（古いことがある）`);
    return RESERVED_FALLBACK;
  }
}
const RESERVED = await loadReserved();

// ---- 骨組み ----
if (!html.includes(`href="${PARTS_BASE}guide.css"`)) errors.push(`guide.css を ${PARTS_BASE} から読んでいない`);
if (!html.includes(`src="${PARTS_BASE}guide.js"`)) errors.push(`guide.js を ${PARTS_BASE} から読んでいない`);
if (!/<title>[^<]+<\/title>/.test(html)) errors.push("<title> が無い");
if (!/id="guideFallback"[^>]*\bhidden\b/.test(html)) errors.push('共通部品を読めないときの案内（<p id="guideFallback" hidden>）が無い');

const svgMatch = /<svg\b[^>]*\bid="sceneSvg"[^>]*>[\s\S]*?<\/svg>/.exec(html);
if (!svgMatch) errors.push('<svg id="sceneSvg"> が無い');
const svg = svgMatch ? svgMatch[0] : "";
const svgOpen = svg.slice(0, svg.indexOf(">") + 1);
if (svg && !/viewBox="0 0 960 540"/.test(svgOpen)) errors.push('sceneSvg の viewBox が "0 0 960 540" でない');
if (svg && !/display:\s*none/.test(svgOpen)) errors.push('sceneSvg に style="display: none" が無い（共通部品を読めないときに、図が重なって見える）');
if (/<defs\b|id="g-toast"|id="grid"/.test(svg)) warnings.push("sceneSvg に <defs>・方眼・通知がある（共通部品が足すので、ページには書かない）");

const svgIds = new Set([...svg.matchAll(/\bid="([^"]+)"/g)].map((m) => m[1]));
const duplicated = [...svg.matchAll(/\bid="([^"]+)"/g)].map((m) => m[1]).filter((id, i, all) => all.indexOf(id) !== i);
if (duplicated.length) errors.push(`図の中で id が重なっている: ${[...new Set(duplicated)].join(", ")}`);

// ---- ページのスクリプト（src の無い <script>）----
const scripts = [...html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/g)].filter((m) => !/\bsrc=/.test(m[1])).map((m) => m[2]);
const code = scripts.join("\n;\n");
const jsAt = html.lastIndexOf(`src="${PARTS_BASE}guide.js"`);
if (jsAt >= 0 && html.indexOf("const SCENES") > jsAt) errors.push("guide.js を、GUIDE・CHAPTERS・SCENES より前に読み込んでいる");

for (const m of code.matchAll(/^\s*(?:async\s+)?(?:function\s+|const\s+|let\s+|var\s+)([A-Za-z0-9_$]+)/gm)) {
  if (RESERVED.has(m[1])) errors.push(`共通部品と同じ名前を定義している: ${m[1]}`);
}

let data;
try {
  // 何を呼ばれても黙って受ける代役（ページの先頭で document に触っていても、データだけは取り出せるようにする）
  const stub = new Proxy(function () {}, { get: (_t, key) => (key === Symbol.toPrimitive ? () => "" : stub), apply: () => stub, construct: () => stub });
  const sandbox = { document: stub, window: stub, console: { log() {}, warn() {}, error() {} }, setTimeout() {}, clearTimeout() {} };
  data = vm.runInNewContext(
    `${code}\n;({ GUIDE, CHAPTERS, SCENES, hooks: { renderSceneActions: typeof renderSceneActions, onBeforePhase: typeof onBeforePhase, resetDemos: typeof resetDemos } })`,
    sandbox,
    { timeout: 3000 },
  );
} catch (e) {
  errors.push(`ページのスクリプトを読めない: ${e.message}`);
}

if (data) {
  const { GUIDE, CHAPTERS, SCENES, hooks } = data;
  for (const key of ["badge", "heading"]) if (!GUIDE?.[key]) errors.push(`GUIDE.${key} が無い`);
  if (!Array.isArray(CHAPTERS) || !CHAPTERS.length) errors.push("CHAPTERS が空");
  if (!Array.isArray(SCENES) || !SCENES.length) errors.push("SCENES が空");

  const chapterIds = new Set((CHAPTERS || []).map((c) => c.id));
  for (const c of CHAPTERS || []) {
    if (!c.tab || !c.full) errors.push(`章 ${c.id}: tab か full が無い`);
    if (!(SCENES || []).some((s) => s.chapterId === c.id)) errors.push(`章 ${c.id}（${c.tab}）: シーンが 1 つも無い（タブに出ない）`);
  }

  const usedLayers = new Set();
  let usesAction = false;
  for (const sc of SCENES || []) {
    const name = `シーン ${sc.subIndex ?? "?"}`;
    for (const key of SCENE_TEXT_FIELDS) if (typeof sc[key] !== "string" || !sc[key].trim()) errors.push(`${name}: ${key} が無い`);
    if (!chapterIds.has(sc.chapterId)) errors.push(`${name}: chapterId ${sc.chapterId} が CHAPTERS に無い`);
    if (sc.action) usesAction = true;
    if ("yaml" in sc) errors.push(`${name}: yaml は使えない（refs に書く）`);

    if (sc.svgId) {
      if (usedLayers.has(sc.svgId)) warnings.push(`${name}: svgId ${sc.svgId} を、別のシーンも使っている`);
      usedLayers.add(sc.svgId);
      const layer = new RegExp(`<g\\b[^>]*\\bid="${sc.svgId}"[^>]*>`).exec(svg);
      if (!layer) {
        errors.push(`${name}: 図に <g id="${sc.svgId}"> が無い`);
      } else {
        if (!/class="[^"]*\bscene-layer\b[^"]*\bhidden\b/.test(layer[0])) errors.push(`${name}: <g id="${sc.svgId}"> の class が "scene-layer hidden" でない`);
        const next = svg.indexOf('class="scene-layer', layer.index + layer[0].length);
        const body = svg.slice(layer.index, next < 0 ? svg.length : next);
        if (!/class="[^"]*\bphase-before\b/.test(body)) errors.push(`${name}: 図に phase-before が無い`);
        if (!/class="[^"]*\bphase-after\b/.test(body)) errors.push(`${name}: 図に phase-after が無い`);
      }
    }

    for (const key of ["refs", "commands"]) {
      for (const item of sc[key] || []) {
        if (!item.code || !item.desc) errors.push(`${name}: ${key} のカードに code か desc が無い`);
        for (const id of item.focus || []) if (!svgIds.has(id)) errors.push(`${name}: ${key} の focus "${id}" が図に無い`);
      }
    }
    for (const q of sc.questions || []) if (!q.q || !q.intent) errors.push(`${name}: questions に q か intent が無い`);

    for (const key of ["narrationBefore", "narrationAfter"]) {
      const latin = (sc[key] || "").match(/[A-Za-z][A-Za-z0-9]*/g);
      if (latin) warnings.push(`${name}: ${key} に英字が残っている（読み間違いの元）: ${[...new Set(latin)].join(", ")}`);
      if (/\d・\d/.test(sc[key] || "")) warnings.push(`${name}: ${key} で数字を「・」で区切っている（VOICEVOX は小数点として読む。「、」にする）`);
    }
  }
  for (const id of svgIds) if (/^sc-/.test(id) && !usedLayers.has(id) && new RegExp(`id="${id}"[^>]*scene-layer`).test(svg)) warnings.push(`図の <g id="${id}"> を、どのシーンも使っていない`);
  if (usesAction && hooks.renderSceneActions !== "function") errors.push("action を持つシーンがあるのに、renderSceneActions が無い");
  if (hooks.renderSceneActions === "function" && hooks.resetDemos !== "function") warnings.push("体験ボタンがあるのに resetDemos が無い（シーンを替えたときに、体験の状態が残る）");
}

for (const w of warnings) console.log(`注意: ${w}`);
for (const e of errors) console.log(`問題: ${e}`);
console.log(errors.length ? `\n問題 ${errors.length} 件、注意 ${warnings.length} 件` : `\n問題なし（注意 ${warnings.length} 件）`);
process.exit(errors.length ? 1 : 0);
