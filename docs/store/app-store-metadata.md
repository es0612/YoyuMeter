# よゆうメーター: App Store に出す文と申告の案

- 作った日: 2026-12-28。状態: 案。App Store Connect（ASC）にはまだ何も入れていない
- 元にしたもの: main の 7dff234 のコードと `docs/concept.md`。アプリ ID 6852593729、Bundle ID com.asapapalab.YoyuMeter
- ページの公開・ASC への入力・審査への提出は、それぞれ先に shinya の OK をもらう
- 形は、さかいめ（es0612/Sakaime の `docs/store/`）にそろえた

## 1. 名前・サブタイトル・カテゴリ

| 項目 | 案 | 字数（上限） |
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

## 5. スクリーンショット（まだ撮っていない）

今夜からの改善（下の 6）が main に入ってから、さかいめと同じ `screenshots` ワークフローで撮る。必要な大きさは iPhone 6.9 インチと iPad 13 インチ。

| 順 | 一言の案 | 画面 |
| --- | --- | --- |
| 1 | 余裕の減りに、早めに気づく | サイン（メーターと7日の帯） |
| 2 | 朝、できていたら1タップ | サインを決める |
| 3 | 今週やめるのは、1つだけ | やめる（いま忙しくしているもの） |
| 4 | 余裕に合わせて、ルールを変える | マイルール（低い の日） |

## 6. 夜間の改善が入ったら直す所

この案は、今の main でできることだけを書いた。次のイシューが main に入ったら書き足す。

| イシュー | 直す所 |
| --- | --- |
| #15 サインの名前を直す・消す前に確かめる | ページの「よくある質問」に、サインの名前を直す手順を足す。「サインを消したい」の答えに、確認が出ることを足す |

## 7. 年齢区分の質問の答え（案）

暴力・性的な内容・ギャンブル・Web の自由な閲覧・ユーザー同士のやりとり・位置情報の共有・広告・課金は、どれも「なし／いいえ」。

2 つだけ注意がいる。

| 質問 | 案 | 理由 |
| --- | --- | --- |
| アルコール・タバコ・薬物の使用または言及 | 入力例の「お酒」を別の例に替えて「なし」 | 今のアプリは、マイルールの画面に「お酒」「2 杯まで」「1 杯まで」「今日は飲まない」という例を出す。このまま出すなら「まれ／軽度」と答えるのが正直で、Apple の表では 13+ になる |
| 健康やウェルネスの話題 | いいえ | Apple の説明は「セルフケアや生活習慣の勧めを提供する内容」。このアプリは、自分で書いたことを数えて見せるだけで、助言は出さない |

どちらも「なし／いいえ」なら、見込みは 4+。例を替える所は `MyRulesView.swift` の 5 か所（例: 「夜の作業」「23 時まで」「22 時まで」「今日はしない」）。[Apple の年齢区分の表](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/)（2026-12-28 に確認）

## 8. App のプライバシー

「データを収集していない」。通信も計測も外部の SDK も無い。`app/YoyuMeter/PrivacyInfo.xcprivacy` とも合う。

## 9. URL（まだ公開していない）

| 項目 | 公開したときの URL |
| --- | --- |
| サポート | https://es0612.github.io/YoyuMeter/ |
| プライバシーポリシー | https://es0612.github.io/YoyuMeter/privacy-policy.html |

元のファイルは `docs/store/site/`。公開は、この中身だけを `gh-pages` ブランチに置く（このリポジトリは公開なので、さかいめと同じ形でできる）。ポリシーの制定日は、公開する日に合わせて直す。

## 10. 配信の設定（案。さかいめにそろえた）

| 項目 | 案 |
| --- | --- |
| 配信する国 | 中国本土を外した全部（画面は日本語だけ） |
| 公開のしかた | 審査に通った後、手動で公開 |
| 第三者のコンテンツ | 含まない |
| 著作権 | 2026 AsaPapaLab |
| サインイン | 不要 |
| Mac・Vision Pro での配信 | しない |
| 版 | 1.0。今の TestFlight は 0.1.0 (2) なので、出す前に版とビルド番号を上げて作り直す |

## 11. 出す前に決めること

- 入力例の「お酒」を替えるか（上の 7）。おすすめは替える。
- iPad にも出すか。今の設定は iPhone と iPad の両方で、出すなら iPad のスクリーンショットも要る。iPad での見え方はまだ確かめていない。
- 最初の版は無料で、課金は入れない案にした（今のコードに課金が無いため）。`docs/concept.md` の「売り方（仮）」の買い切りは、出した後に決める。

## 12. 審査のためのメモ

さかいめと同じく、最初から使い方を入れておく。実機の画面収録も付ける案にする。

> Yoyu Meter (よゆうメーター, "breathing-room meter") helps busy people notice when they are running out of slack. Users choose one to three things they only manage to do when life is not too busy, and check them off each morning. No sign-in or setup is needed.
>
> How to use:
> 1. On first launch, tap one or more examples, or type your own, then tap "このサインで始める" (start with these signs).
> 2. On the first tab, tap a sign to mark it as done today. The meter shows the share of the last 7 days with at least one sign done.
> 3. On the second tab, tap "忙しくしているものを並べておく" (list what keeps you busy), add an item, and tap "今週やめる" (stop this week).
> 4. On the third tab, tap "マイルールを足す" (add a rule) and write a rule for each level. The rule for today's level is shown. The segmented control previews the other levels.
>
> The message suggesting that the user stop one thing appears only from the fifth day of use, when 4 or more of the last 5 days were missed, so it does not appear on a new install.
>
> Health: The app does not read Health data, does not give medical or wellness advice, and does not diagnose anything. The meter is only a count of the user's own check marks.
>
> Privacy: The app makes no network connections. All records stay on the device.
>
> External services: None. The app uses only Apple frameworks (SwiftUI and SwiftData). There are no third-party SDKs, servers, analytics, ads, in-app purchases, or AI services. The app works the same in every region, and its interface is in Japanese.
