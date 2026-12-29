// ストア用の画像を作る: compose.html（4 枚つながった 1 つの絵）を開き、1 枚ずつ切り出す。
// 使い方（リポジトリの一番上で。Playwright が要る）: node docs/store/screenshots/compose.mjs [raw のフォルダ] [出力のフォルダ]
// 入力は raw/iphone と raw/ipad の 4 枚ずつ、出力は iphone（1320x2868）と ipad（2064x2752）の 4 枚ずつと、並べた sheet-*.png。
import { createRequire } from 'node:module';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { existsSync, mkdirSync } from 'node:fs';
import path from 'node:path';
const { chromium } = createRequire(import.meta.url)('playwright');

const here = path.dirname(fileURLToPath(import.meta.url));
const raw = path.resolve(process.argv[2] ?? path.join(here, 'raw'));
const out = path.resolve(process.argv[3] ?? here);
const names = ['1-signs', '2-setup', '3-quit', '4-rules'];
const kinds = { iphone: [1320, 2868], ipad: [2064, 2752] };

const browser = await chromium.launch();
for (const [kind, [width, height]] of Object.entries(kinds)) {
  if (!names.every((name) => existsSync(path.join(raw, kind, `${name}.png`)))) { console.log(`${kind}: raw が 4 枚そろっていないので飛ばす`); continue; }
  const page = await browser.newPage({ viewport: { width: width * 4, height } });
  const url = pathToFileURL(path.join(here, 'compose.html'));
  url.search = new URLSearchParams({ kind, raw: pathToFileURL(path.join(raw, kind)).href });
  await page.goto(url.href, { waitUntil: 'networkidle' });
  await page.evaluate(() => document.fonts.ready);
  if (!(await page.evaluate(() => document.fonts.check('900 40px "Noto Sans JP"', '余')))) throw new Error('文字のファイルを読めていない');
  mkdirSync(path.join(out, kind), { recursive: true });
  for (const [i, name] of names.entries()) {
    await page.screenshot({ path: path.join(out, kind, `${name}.png`), clip: { x: width * i, y: 0, width, height } });
  }
  await page.screenshot({ path: path.join(out, `sheet-${kind}.png`) });
  await page.close();
}
await browser.close();
