<h1><a href="https://apps.apple.com/jp/app/id6852593729"><!-- 絵:hero --><picture><source media="(min-width: 481px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/hero-narrow-dark.svg"><img src="docs/readme/hero-narrow-light.svg" width="100%" align="absbottom" alt=""></picture><picture><source media="(max-width: 480px), (min-width: 668px) and (max-width: 767px), (min-width: 932px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/hero-compact-dark.svg"><img src="docs/readme/hero-compact-light.svg" width="100%" align="absbottom" alt=""></picture><picture><source media="(max-width: 667px), (min-width: 768px) and (max-width: 931px), (min-width: 1266px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/hero-mid-dark.svg"><img src="docs/readme/hero-mid-light.svg" width="100%" align="absbottom" alt=""></picture><picture><source media="(max-width: 1265px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/hero-dark.svg"><img src="docs/readme/hero-light.svg" align="absbottom" alt="よゆうメーター。余裕の減りに、早めに気づく。できない日が増えると針が「低い」へ下がり、やめるものを 1 つ決めると「余裕あり」へ戻る"></picture><!-- /絵 --></a></h1>

**よゆうメーター（YoyuMeter）**: 忙しいときほど、余裕があったらやること（朝活など）を黙って削ってしまい、2 週間たってから「余裕がなかった」と気づく。その「やれなかった」を、余裕の目盛りとして先に見せる iPhone・iPad アプリです。

<p><a href="https://apps.apple.com/jp/app/id6852593729"><!-- 絵:store --><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/store-dark.svg"><img src="docs/readme/store-light.svg" align="absbottom" alt="App Store でよゆうメーターを見る"></picture><!-- /絵 --></a></p>

App Store: [よゆうメーター](https://apps.apple.com/jp/app/id6852593729)（無料。広告とアプリ内課金はありません。iPhone と iPad、iOS 18 以上）

[使い方](#use) ／ [画面](#screens) ／ [開発メモ](#dev)

<h2><a id="use"></a><!-- 絵:h-use --><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/h-use-dark.svg"><img src="docs/readme/h-use-light.svg" align="absbottom" alt="使い方"></picture><!-- /絵 --></h2>

<p><!-- 絵:use --><picture><source media="(min-width: 481px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/use-narrow-dark.svg"><img src="docs/readme/use-narrow-light.svg" width="100%" align="absbottom" alt=""></picture><picture><source media="(max-width: 480px), (min-width: 668px) and (max-width: 767px), (min-width: 932px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/use-compact-dark.svg"><img src="docs/readme/use-compact-light.svg" width="100%" align="absbottom" alt=""></picture><picture><source media="(max-width: 667px), (min-width: 768px) and (max-width: 931px), (min-width: 1266px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/use-mid-dark.svg"><img src="docs/readme/use-mid-light.svg" width="100%" align="absbottom" alt=""></picture><picture><source media="(max-width: 1265px)" srcset="docs/readme/hide.svg" width="0" height="0"><source media="(prefers-color-scheme: dark)" srcset="docs/readme/use-dark.svg"><img src="docs/readme/use-light.svg" align="absbottom" alt="1. サインを決める: 余裕があるときだけ、自然にできていること。2. 朝に 1 タップ: けさ、できた？ に丸を付けるだけ。3. 1 つ、やめる: 下がったら足さずに、手放すものを選ぶ"></picture><!-- /絵 --></p>

- **測り方**: 余裕があるときだけ自然にできている行動を「サイン」に 1〜3 個決め、毎朝できたかを 1 タップで付ける。直近 7 日でできた割合がメーターになる。気分の自己採点・ヘルスケア・予定表は使わない。
- **下がったら**: 何かを足すのではなく「今週やめる 1 つ」を選ぶ。翌週、サインが戻ったかで効いたかが分かる。
- **その日の判断**: 余裕の低い日は、自分で決めたマイルール（夜の作業・新しい予定など）が 1 段きびしく表示される。

<h2><a id="screens"></a><!-- 絵:h-screens --><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/h-screens-dark.svg"><img src="docs/readme/h-screens-light.svg" align="absbottom" alt="画面"></picture><!-- /絵 --></h2>

<p><!-- 絵:screens --><picture><source media="(max-width: 667px)" srcset="docs/readme/screens-tall.webp"><img src="docs/readme/screens.webp" width="100%" alt="アプリの画面 4 枚。サイン、サインを決める、やめる、マイルール"></picture><!-- /絵 --></p>

<h2><a id="dev"></a>開発メモ</h2>

詳しい考え方・似たアプリとの違いは [docs/concept.md](docs/concept.md)、触れる試作は [docs/prototype.html](docs/prototype.html)（ブラウザで開く）。

### 技術

SwiftUI / SwiftData / Swift Testing。データは端末の中だけ。進め方は [CLAUDE.md](CLAUDE.md)。

### この README の絵

絵は `docs/readme/gen/gen.mjs` が作ります。SVG は手で直さず、文や数字は `gen.mjs` の `DATA` を直して流します（`docs/readme/` の SVG と、この README の絵のタグが入れ替わります）。画面の画像（`docs/readme/screens*.webp`）は、ストアの画像を並べて小さくしたものです。

```bash
npm i --no-save opentype.js @expo-google-fonts/noto-sans-jp && node docs/readme/gen/gen.mjs
```
