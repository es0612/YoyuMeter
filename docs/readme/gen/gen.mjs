// よゆうメーターの README の絵: node docs/readme/gen/gen.mjs（リポジトリの一番上で流す）
// npm i --no-save opentype.js @expo-google-fonts/noto-sans-jp
// 文や数字は DATA だけを直す。1 回流すと、4 つの幅 × 明暗の全部が出る
import { Motion, at, build, check, circ, line, pick, r1, rr, shape, steps, storeButton, svg, typeset } from './kit.mjs'
const { W, text, mid } = typeset({ 9: ['noto-sans-jp', 'NotoSansJP', '900Black'], 7: ['noto-sans-jp', 'NotoSansJP', '700Bold'] })

// ---- 中身（出どころ: docs/concept.md、ストアの文、YoyuLevel.swift の段の境目）
const DATA = {
  name: 'よゆうメーター', sub: '余裕の減りに、早めに気づく',
  days: '火水木金土日月', bands: [[0, .45, '低い'], [.45, .7, 'ふつう'], [.7, 1, '余裕あり']],
  quit: '夜のメール返信',
  steps: [['サインを決める', ['余裕があるときだけ、', '自然にできていること']], ['朝に 1 タップ', ['けさ、できた？ に', '丸を付けるだけ']], ['1 つ、やめる', ['下がったら足さずに、', '手放すものを選ぶ']]],
}
// ---- 色（AppPalette.swift と同じ）
const T = {
  light: { page: '#f4f0e8', card: '#ffffff', ink: '#24211e', sub: '#655f57', coral: '#ff7558', pale: '#ffb9a8', wash: '#ffe2da', quiet: '#d6d1c6', out: '#8f877b', acc: '#b93a1e', night: '#24211e', nc: '#ffffff' },
  dark: { page: '#2c2926', card: '#3a3632', ink: '#f5f1ea', sub: '#c4bcb1', coral: '#ff7558', pale: '#9a5545', wash: '#4a2e27', quiet: '#57514a', out: '#8f877b', acc: '#ff9b84', night: '#151311', nc: '#ffffff' },
}
const arc = (cx, cy, R, a, b, c, sw) => { const p = v => [r1(cx - R * Math.cos(Math.PI * v)), r1(cy - R * Math.sin(Math.PI * v))].join(' '); return `<path d="M${p(a + (a ? .008 : 0))}A${r1(R)} ${r1(R)} 0 0 1 ${p(b - (b < 1 ? .008 : 0))}" fill="none" stroke="${c}" stroke-width="${r1(sw)}"/>\n` }
const gauge = (cx, cy, R, t) => DATA.bands.map(([a, b], i) => arc(cx, cy, R, a, b, [t.quiet, t.pale, t.coral][i], R * .33)).join('')
// 針。真上を向けて描き、角度は動きで付ける
const needle = (cx, cy, R, t) => shape(`M${r1(cx - R * .075)} ${r1(cy)}L${r1(cx - 1.5)} ${r1(cy - R * .98)}h3L${r1(cx + R * .075)} ${r1(cy)}z`, t.ink) + circ(cx, cy, R * .115, t.ink)
const deg = v => (v - .5) * 180

// ---- 冒頭の絵: できない日が増えて針が下がり、1 つやめると戻る
function hero(w, th, stop) {
  const t = T[th], m = new Motion(15, stop), side = w >= 600
  const H = pick(w, 306, 262, 508, 432), P = pick(w, 42, 28, 28, 20)
  const R = pick(w, 122, 92, 118, 98), gx = side ? w - pick(w, 196, 142) : w / 2, gy = pick(w, 206, 172, 292, 248)
  const nz = pick(w, 54, 39, 52, 38), sz = pick(w, 20.5, 15.5, 19, 15.5), ny = pick(w, 100, 78, 76, 60)
  let b = rr(0, 0, w, H, 18, t.page) + text(DATA.name, P - 2, ny, nz, t.ink, 9) + text(DATA.sub, P, ny + nz * .78, sz, t.acc, 7)
  // メーター
  b += gauge(gx, gy, R, t)
  const lz = pick(w, 14, 12, 14, 12.5), out = R * 1.165 + 8, la = Math.PI * .575
  b += text('低い', gx - R, gy + lz * 1.5, lz, t.ink, 7, 'm') + text('余裕あり', gx + R, gy + lz * 1.5, lz, t.ink, 7, 'm') + text('ふつう', gx - out * Math.cos(la), gy - out * Math.sin(la) - 2, lz, t.ink, 7, 'm')
  const drop = [[2, .71], [2.7, .57], [3.4, .43]], back = [[9, .57], [9.8, .71], [10.6, .86]]
  const ks = [[0, { r: deg(.86) }]]; for (const [s, v] of [...drop, ...back]) ks.push([s, { r: ks.at(-1)[1].r }], [s + .3, { r: deg(v) + (s > 5 ? 5 : -5) }], [s + .5, { r: deg(v) }])
  // 動きを止めた人には、余裕ありの向きで見せる
  b += at(gx, gy, `<g transform="rotate(${r1(deg(.86))})">` + m.g(ks.map(([s, v]) => [s, { r: v.r - deg(.86) }]), needle(0, 0, R, t)) + '</g>')
  // 今日は「…」
  const tz = pick(w, 22, 18, 22, 19), ty = gy + R * .115 + tz * 1.65, say = (s, a, rest) => m.show(a, text(`今日は「${s}」`, gx, ty, tz, t.ink, 9, 'm'), rest)
  b += say('余裕あり', [[0, 2.8], [9.9, 15]], true) + say('ふつう', [[2.95, 3.5], [9.1, 9.75]], false) + say('低い', [[3.65, 8.95]], false)
  // 7 日の丸
  const dr = pick(w, 16, 12.5, 18, 14), dg = pick(w, 12, 9, 12, 9), span = dr * 14 + dg * 6, dx = side ? P : (w - span) / 2, dy = side ? pick(w, 184, 146) : gy + R * .115 + tz * 2.4 + dr
  ;[...DATA.days].forEach((d, i) => {
    const x = dx + dr + i * (dr * 2 + dg), k = [4, 2, 5].indexOf(i), on = circ(x, dy, dr, t.coral) + check(x - dr * .04, dy + dr * .06, dr * .46, '#24211e', dr * .17)
    b += circ(x, dy, dr, t.quiet)
    if (i !== 3) b += k < 0 ? on : m.g([[0, {}], [drop[k][0], {}], [drop[k][0] + .25, { o: 0, s: .5 }], [back[k][0] - .2, { o: 0, s: .5 }], [back[k][0], { s: 1.2 }], [back[k][0] + .2, {}]], on, x, dy)
    b += text(d, x, dy + dr + lz * 1.25, lz * .92, t.sub, 7, 'm')
  })
  // 今週やめる 1 つ
  const cw = side ? pick(w, 378, 268) : w - P * 2, ch = pick(w, 46, 40, 48, 42), cx = P, cy = H - ch - pick(w, 28, 22, 24, 20), cz = pick(w, 16, 13.5, 16.5, 13.8)
  const chosen = rr(cx, cy, cw, ch, 13, t.coral) + circ(cx + ch * .5, cy + ch / 2, ch * .26, '#24211e') + check(cx + ch * .49, cy + ch * .52, ch * .12, '#ffffff', 2.6) + text(DATA.quit, cx + ch * .92, cy + ch / 2 + cz * .36, cz, '#24211e', 9) + text('今週やめる', cx + cw - 14, cy + ch / 2 + cz * .33, cz * .86, '#24211e', 7, 'e')
  const ask = rr(cx, cy, cw, ch, 13, t.night) + text('今週やめる 1 つを選ぶ', cx + 16, cy + ch / 2 + cz * .36, cz, t.nc, 9) + line(`M${r1(cx + cw - 22)} ${r1(cy + ch / 2 - 6)}l6 6l-6 6`, t.coral, 3)
  b += m.g([[0, {}], [1.6, {}], [1.9, { o: 0 }], [6.4, { o: 0, s: .96 }], [6.6, { s: 1.03 }], [6.8, {}]], chosen, cx + cw / 2, cy + ch / 2)
  b += m.g([[0, { o: 0, y: 14 }], [4, { o: 0, y: 14 }], [4.35, { y: -3 }], [4.55, {}], [6.5, {}], [6.65, { o: 0 }], [15, { o: 0, y: 14 }]], ask, 0, 0, true)
  return svg(w, H, m, b)
}

// ---- 使い方の 3 枚
function use(w, th, stop) {
  const t = T[th], m = new Motion(7, stop)
  const art = [
    (x, y, k) => { let s = ''; ['朝活', '昼に 10 分散歩'].forEach((n, i) => { const ww = 148 * k, h = 32 * k, yy = y - 36 * k + i * 40 * k; s += m.g([[0, {}], [.6 + i * .7, {}], [.8 + i * .7, { x: 5 }], [1.1 + i * .7, {}]], rr(x - ww / 2, yy, ww, h, 10 * k, t.page) + circ(x - ww / 2 + 17 * k, yy + h / 2, 9 * k, t.coral) + line(`M${r1(x - ww / 2 + 12.5 * k)} ${r1(yy + h / 2)}h${9 * k}m${-4.5 * k} ${-4.5 * k}v${9 * k}`, '#24211e', 2.4 * k) + text(n, x - ww / 2 + 34 * k, yy + h / 2 + 5 * k, 14 * k, t.ink, 7)) }); return s },
    (x, y, k) => { const R = 32 * k; return circ(x, y, R, t.page, ` stroke="${t.out}" stroke-width="${3 * k}"`)
      + m.g([[0, {}], [2, {}], [2.15, { o: 0, s: .6 }], [3, { o: 0, s: .6 }], [3.2, { s: 1.15 }], [3.45, {}]], circ(x, y, R + 1.5 * k, t.coral) + check(x - 1, y + 2 * k, 15 * k, '#24211e', 5.5 * k), x, y)
      + m.g([[0, { o: 0, s: .9 }], [3.1, { o: 0, s: .9 }], [3.25, { o: .9 }], [4.1, { o: 0, s: 1.5 }]], circ(x, y, R + 3 * k, 'none', ` stroke="${t.coral}" stroke-width="3"`), x, y, true) },
    (x, y, k) => { let s = ''; const ww = 148 * k, h = 25 * k; [DATA.quit, '調べもの', '資料の作り直し'].forEach((n, i) => { const yy = y - 43 * k + i * 30 * k, row = (bg, fg) => rr(x - ww / 2, yy, ww, h, 8 * k, bg) + text(n, x - ww / 2 + 28 * k, yy + h / 2 + 4.6 * k, 12.5 * k, fg, 7)
      s += row(t.page, t.ink) + circ(x - ww / 2 + 15 * k, yy + h / 2, 6.5 * k, 'none', ` stroke="${t.out}" stroke-width="2"`)
      if (!i) s += m.g([[0, {}], [3.6, {}], [3.8, { o: 0 }], [4.7, { o: 0, s: .95 }], [4.9, { s: 1.06 }], [5.1, {}]], row(t.coral, '#24211e') + circ(x - ww / 2 + 15 * k, yy + h / 2, 7.5 * k, '#24211e') + check(x - ww / 2 + 14.7 * k, yy + h / 2 + .6, 3.6 * k, '#fff', 1.9), x, yy + h / 2) }); return s },
  ]
  const [b, H] = steps(w, m, { text, mid }, DATA.steps.map(([n, d], i) => ({ t: n, d, art: art[i] })), { card: t.card, line: th === 'light' ? '#e5dfd3' : '#57514a', ink: t.ink, sub: t.sub, w1: 9, w2: 7 })
  return svg(w, H, m, b)
}

// ---- 見出し: 小さなメーター。針の向きが章で変わる
export const heads = [['use', '使い方'], ['screens', '画面']]
export function head(i, th, stop) {
  const t = T[th], m = new Motion(6, stop), R = 21, z = 21.5, s = heads[i][1], v = [.57, .86][i]
  return svg(Math.ceil(64 + W(s, z, 9) + 2), 46, m, gauge(26, 34, R, t) + at(26, 34, `<g transform="rotate(${r1(deg(v))})">` + m.g([[0, {}], [3, {}], [3.3, { r: 14 }], [3.7, { r: -6 }], [4, {}]], needle(0, 0, R, t)) + '</g>') + text(s, 62, 33, z, t.ink, 9))
}
export const store = th => storeButton({ text, W }, 'App Store でよゆうメーターを見る', '#ff7558', '#24211e', 9)
export const FIGS = { hero: [hero, 15], use: [use, 7] }

if (process.argv[1]?.endsWith('gen.mjs')) build({ figs: FIGS, heads, head, store, storeText: 'App Store でよゆうメーターを見る',
  alt: { hero: 'よゆうメーター。余裕の減りに、早めに気づく。できない日が増えると針が「低い」へ下がり、やめるものを 1 つ決めると「余裕あり」へ戻る', use: DATA.steps.map(([n, d], i) => `${i + 1}. ${n}: ${d.join('')}`).join('。') },
  photos: { screens: 'アプリの画面 4 枚。サイン、サインを決める、やめる、マイルール' } })
