# よゆうメーター: App Store に出す文と申告

- 作った日: 2026-12-28。2026-12-29 に夜間の改善（#15）に合わせて直した。状態: 1.0 (3) は 2027-01-01 に審査を通り、公開した（タグ `v1.0`）。次は 1.1 (4)（新しい見た目と、きのうの分の「取り消す」。まだビルドしていない）。1.0 のときは、App Store Connect（ASC）には、この文書のとおり入れて読み戻した
- 元にしたもの: main の dce2026 のコードと `docs/concept.md`。アプリ ID 6852593729、Bundle ID com.asapapalab.YoyuMeter
- ページの公開は 2026-12-28 に shinya がカードで OK。ASC への入力と審査への提出も、2026-12-29 に shinya がカードで OK。審査に通った後の公開は、別に OK をもらう
- 形は、さかいめ（es0612/Sakaime の `docs/store/`）にそろえた

## 1. 名前・サブタイトル・カテゴリ

| 項目 | 内容 | 字数（上限） |
| --- | --- | --- |
| 名前 | よゆうメーター - 余裕の減りに気づく | 19（30） |
| サブタイトル | 朝の1タップで測り、やめる1つを決める | 19（30） |
| 1 番目のカテゴリ | ライフスタイル | — |
| 2 番目のカテゴリ | 仕事効率化 | — |
| 価格 | 無料（広告・アプリ内課金なし） | — |
| 端末 | iPhone と iPad（iOS 18 以上） | — |

ホーム画面の名前は「よゆうメーター」のまま。「ヘルスケア／フィットネス」は選ばない。体のデータを使わず、健康の助言もしないため。

## 2. プロモーション用テキスト（170 字まで。今 92 字）

忙しくなると、いつのまにか消えている習慣はありませんか。余裕があるときだけできていることを「サイン」に決めて、朝に1タップ。7日分のメーターで、余裕が減ってきたことに早めに気づけます。

## 3. 説明文（4000 字まで。今 630 字）

好きで続けていた朝の時間が、気づいたら2週間なくなっていた。
忙しいときほど、余裕が減っていることに自分では気づけません。

よゆうメーターは、「余裕があるときだけ自然にできていること」を目印にして、余裕の減りに早めに気づくためのアプリです。

【使い方】
1. 余裕のサインを1〜3個決める（例: 朝活、昼に10分散歩）
2. 朝、できていたら1タップ
3. 直近7日のうち、サインが1つ以上できた日の割合がメーターになる

【下がったら、やめるものを1つ決める】
サインができない日が続くと、アプリの画面に案内が出ます。「いま忙しくしているもの」を並べておき、その中から今週やめるものを1つだけ選びます。翌週は、メーターがどう変わったかを見返せます。

【余裕に合わせて、マイルールを変える】
「夜の作業は23時まで」のような自分のルールを、「余裕あり」「ふつう」「低い」の3つに分けて書いておけます。その日のメーターに合ったルールが出ます。

【付け忘れても大丈夫】
きのうの記録が1つも無いときは、次の朝にきのうの分を付けられます。

【知っておいてほしいこと】
・気分の点数付けや、睡眠・心拍の読み取りはしません。見るのは、自分で決めたサインだけです
・メーターは自分で付けた記録の割合です。体や心の状態を診断するものではありません
・通知は出しません
・通信はしません。記録は端末の中だけに残ります
・広告、アプリ内課金、アカウント登録はありません

## 4. キーワード（100 字まで、カンマ区切り。今 85 字）

朝活,習慣,疲れ,忙しい,休む,やめること,マイルール,振り返り,記録,生活,リズム,働きすぎ,時間,見直し,ゆとり,チェック,手放す,共働き,子育て,一週間,ルーティン

## 5. スクリーンショット（2026-12-29 に、新しい見た目で作り直した）

`docs/store/screenshots/` にある。iPhone 6.9 インチ（1320x2868）と iPad 13 インチ（2064x2752）の 4 枚ずつ。単純なスクショにはせず、4 枚を横に並べると 1 つの絵に見えるように描く（2026-12-29 shinya の希望）。1〜2 枚目は大きなメーターが、3〜4 枚目は珊瑚色の丸が、となりの画像へ続く。電話の中は本物の画面で、描き変えない。

作り方: `screenshots` ワークフローが GitHub の Mac で画面を撮って `raw/` にコミットし、`node docs/store/screenshots/compose.mjs` が文とデザインを付ける（見た目は `compose.html`。Playwright が要る）。並べた姿は `sheet-iphone.png` と `sheet-ipad.png`。撮影だけに使うアプリは `app/StoreShots/`、その設定は `app/screenshots.yml` にあり、配信するアプリには入らない。名前や記録は架空の見本。画面を変えた版を出す前に撮り直す。

| 順 | 見出しと説明 | 画面 |
| --- | --- | --- |
| 1 | 余裕の減りに、早めに気づく／朝の 1 タップで、いまの余裕が針で出る | サイン（メーターの針と 7 日の丸） |
| 2 | 余裕のサインは、自分で決める／朝活、散歩、早起き。続いているかで測る | サインを決める |
| 3 | 今週やめるのは、1 つだけ／足すより先に、手放すものを決める | やめる（1 つ選んだところ） |
| 4 | 余裕に合わせて、ルールを変える／低い日に守ることは、先に決めておく | マイルール（低い の日） |

## 6. 夜間の改善に合わせて直した所（2026-12-29）

| イシュー | 直した所 |
| --- | --- |
| #15 サインの名前を直す・消す前に確かめる | ページの「よくある質問」に、名前を直す手順と、消す前に確認が出ることを足した。説明文は変えていない |

## 7. 年齢区分の質問の答え

暴力・性的な内容・ギャンブル・Web の自由な閲覧・ユーザー同士のやりとり・位置情報の共有・広告・課金は、どれも「なし／いいえ」。

次の 2 つは、答える理由を残しておく。

| 質問 | 答え | 理由 |
| --- | --- | --- |
| アルコール・タバコ・薬物の使用または言及 | なし | マイルールの入力例にあった「お酒」を「夜の作業」に替えた（2026-12-28 shinya がカードで決定）。替えないと「まれ／軽度」になり、Apple の表では 13+ だった |
| 健康やウェルネスの話題 | いいえ | Apple の説明は「セルフケアや生活習慣の勧めを提供する内容」。このアプリは、自分で書いたことを数えて見せるだけで、助言は出さない |

どちらも「なし／いいえ」なら、見込みは 4+。[Apple の年齢区分の表](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/)（2026-12-28 に確認）

ここに書いていない質問（年齢確認の仕組み・下品な言葉・恐怖・出会い系・医療の情報・コンテストなど）も、すべて「なし／いいえ」で答えた（2026-12-29 shinya がカードで決定）。結果は 4+。

## 8. App のプライバシー

「データを収集していない」。通信も計測も外部の SDK も無い。`app/YoyuMeter/PrivacyInfo.xcprivacy` とも合う。

## 9. URL（2026-12-29 に公開）

| 項目 | URL |
| --- | --- |
| サポート | https://es0612.github.io/YoyuMeter/ |
| プライバシーポリシー | https://es0612.github.io/YoyuMeter/privacy-policy.html |

元のファイルは `docs/store/site/`。公開しているのは `gh-pages` ブランチに置いた同じ中身。直すときは、両方をそろえる。

## 10. 配信の設定（さかいめにそろえた）

| 項目 | 内容 |
| --- | --- |
| 配信する国 | 中国本土を外した全部（画面は日本語だけ） |
| 公開のしかた | 審査に通った後、手動で公開 |
| 第三者のコンテンツ | 含まない |
| 著作権 | 2026 AsaPapaLab |
| サインイン | 不要 |
| Mac・Vision Pro での配信 | しない |
| 版 | 公開中: 1.0 (3)（main の 6bbacfc）／次: 1.1 (4) |

## 11. 決めたことと、残っていること

- #29（書いた直後にアプリを終了すると、サインや記録が消えることがある）は、書いたその場で保存するように直してから出した（PR 32）。強制終了の後も残ることはシミュレータで確かめた。実機は未確認。
- iPad にも出した。iPad での見え方は、シミュレータの画像で崩れていないことを確かめた（実機は未確認）。
- 最初の版は無料で、課金は入れなかった（今のコードに課金が無いため）。`docs/concept.md` の「売り方（仮）」の買い切りは、出した後に決める。

## 12. 審査のためのメモ

1.0 では、最初から使い方を入れ、実機の画面収録（1 分 38 秒、iPhone 16 Pro・iOS 27.3.1）も付けた。収録は、提出したビルドと同じコードから作った撮影用の版で撮り、審査メモの最後に英語でそう書いた。

1.1 では次の 2 つを直す。下の文は 1.1 の画面に合わせてある。

- 3 の手順（「やめる」の画面のボタンの名前が変わった）
- 最後に足した画面収録の説明を消す。収録は古い見た目で、新しい版には引き継がれない

> Yoyu Meter (よゆうメーター, "breathing-room meter") helps busy people notice when they are running out of slack. Users choose one to three things they only manage to do when life is not too busy, and check them off each morning. No sign-in or setup is needed.
>
> How to use:
> 1. On first launch, tap one or more examples, or type your own, then tap "このサインで始める" (start with these signs).
> 2. On the first tab, tap a sign to mark it as done today. The meter shows the share of the last 7 days with at least one sign done.
> 3. On the second tab, tap "忙しくしているものを足す" (add what keeps you busy), type an item, tap "足す" (add) and "完了" (done). Then select the item and tap the button at the bottom that ends with "今週やめる" (stop this week).
> 4. On the third tab, tap "マイルールを足す" (add a rule) and write a rule for each level. The rule for today's level is shown. The segmented control previews the other levels.
>
> The message suggesting that the user stop one thing appears only from the fifth day of use, when 4 or more of the last 5 days were missed, so it does not appear on a new install.
>
> Health: The app does not read Health data, does not give medical or wellness advice, and does not diagnose anything. The meter is only a count of the user's own check marks.
>
> Privacy: The app makes no network connections. All records stay on the device.
>
> External services: None. The app uses only Apple frameworks (SwiftUI and SwiftData). There are no third-party SDKs, servers, analytics, ads, in-app purchases, or AI services. The app works the same in every region, and its interface is in Japanese.

## 13. 1.1 の「このバージョンの新機能」（絵文字は使わない）

見た目を、アイコンに合わせて新しくしました。

・最初の画面で、大きなメーターの針が、いまの余裕を見せます
・直近7日の記録が、丸で並んで見えます
・「やめる」は、今週やめる1つを選びやすい画面にしました
・きのうの分を押し間違えても、付けた直後なら取り消せるようになりました

これまでの記録は、そのまま使えます。メーターの計算のしかたは変わりません。

## 14. 1.1 を出すときの手順

- ストア画像を、5 章の新しい 4 枚（iPhone・iPad）に差し替える。#35 の「取り消す」は画像に写らないので、撮り直しは要らない
- 説明文・キーワード・プロモーション用テキストは 1.0 のまま
- 実機で見ること: 1.0 から更新しても記録が残る、きのうの分を「付ける → 取り消す」、VoiceOver での読まれ方
- 公開した後に、サポートのページ（`gh-pages`）へ、「よくある質問」の「付け忘れた」の変更を反映する
