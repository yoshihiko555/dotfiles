#!/usr/bin/env node
// 共通部品（guide.css・guide.js）を直している途中の見た目を、homebase を入れ直さずに確かめるためのページを作る。
// ページの中の部品の URL を、手元の部品のファイル（file://）に差し替えた写しを、一時ディレクトリに書き出す。
// 部品を保存してブラウザを再読み込みすれば、直しがそのまま見える。納得したら homebase install で全部のページに届ける。
//
// 使い方: node preview-parts.mjs [ページ.html] [--parts <部品のフォルダ>] [--serve [ポート]]
//   ページを省くと、このスキルの assets/template.html を使う
//   --parts を省くと、$EXPLAINER_PARTS_DIR、無ければ homebase のリポジトリの web/public/shared/explainer/v1 を使う
//   --serve を付けると、ファイルを書き出す代わりに http://127.0.0.1:<ポート>/ でページと部品を配る（既定は 47390。Ctrl+C で止める）。
//     VOICEVOX はファイルを直接開いたページからの接続を拒否するので、VOICEVOX につながった状態の見た目は、こちらで見る

import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { createServer } from "node:http";
import { homedir, tmpdir } from "node:os";
import { basename, dirname, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const PARTS_BASE = "http://127.0.0.1:47380/shared/explainer/v1/";
const DEFAULT_PARTS_DIR = resolve(homedir(), "ghq/github.com/yoshihiko555/homebase/web/public/shared/explainer/v1");
const SKILL_DIR = resolve(dirname(fileURLToPath(import.meta.url)), "..");

const DEFAULT_SERVE_PORT = 47390;
const PART_TYPES = { "guide.css": "text/css; charset=utf-8", "guide.js": "text/javascript; charset=utf-8" };

const args = process.argv.slice(2);
let partsDir = process.env.EXPLAINER_PARTS_DIR || DEFAULT_PARTS_DIR;
let page = resolve(SKILL_DIR, "assets/template.html");
let servePort;
for (let i = 0; i < args.length; i++) {
  if (args[i] === "--parts") partsDir = args[++i] ?? "";
  else if (args[i] === "--serve") servePort = /^\d+$/.test(args[i + 1] ?? "") ? Number(args[++i]) : DEFAULT_SERVE_PORT;
  else page = resolve(args[i]);
}
partsDir = resolve(partsDir);

for (const name of ["guide.css", "guide.js"]) {
  if (!existsSync(resolve(partsDir, name))) {
    console.error(`部品が見つかりません: ${resolve(partsDir, name)}\n--parts か EXPLAINER_PARTS_DIR で、guide.css・guide.js のあるフォルダを指定してください`);
    process.exit(1);
  }
}
if (!existsSync(page)) {
  console.error(`ページが見つかりません: ${page}`);
  process.exit(1);
}

const html = readFileSync(page, "utf8");
if (!html.includes(PARTS_BASE)) {
  console.error(`このページは ${PARTS_BASE} の部品を読んでいません（別の版か、図解ガイドのページではありません）`);
  process.exit(1);
}

if (servePort !== undefined) {
  // ページと部品は要求のたびに読み直すので、保存してブラウザを再読み込みすれば直しが見える
  const server = createServer((req, res) => {
    const path = new URL(req.url, "http://127.0.0.1").pathname;
    const send = (status, type, body) => {
      res.writeHead(status, { "Content-Type": type, "Cache-Control": "no-store" });
      res.end(body);
    };
    if (req.method !== "GET") return send(405, "text/plain; charset=utf-8", "method not allowed");
    if (path === "/") return send(200, "text/html; charset=utf-8", readFileSync(page, "utf8").replaceAll(PARTS_BASE, "/parts/"));
    const part = path.startsWith("/parts/") ? path.slice("/parts/".length) : "";
    if (part in PART_TYPES) return send(200, PART_TYPES[part], readFileSync(resolve(partsDir, part)));
    send(404, "text/plain; charset=utf-8", "not found");
  });
  server.on("error", (e) => {
    console.error(e.code === "EADDRINUSE" ? `ポート ${servePort} は使われています。--serve <別のポート> で指定してください` : e.message);
    process.exit(1);
  });
  server.listen(servePort, "127.0.0.1", () => {
    console.log(`http://127.0.0.1:${servePort}/`);
    console.error(`ページ: ${page}\n部品: ${partsDir}\nブラウザで開き、ページか部品を保存したら再読み込みしてください。止めるときは Ctrl+C。`);
  });
} else {
  writePreviewFile();
}

function writePreviewFile() {
  const localBase = pathToFileURL(partsDir).href + "/";
  const outDir = resolve(tmpdir(), "explainer-preview");
  mkdirSync(outDir, { recursive: true });
  const out = resolve(outDir, basename(page).replace(/\.html?$/i, "") + ".preview.html");
  writeFileSync(out, html.replaceAll(PARTS_BASE, localBase));

  console.log(out);
  console.error(`部品: ${partsDir}\nこのページをブラウザで開き、部品を保存したら再読み込みしてください。元のページは変えていません。`);
}
