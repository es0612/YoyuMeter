# YoyuMeter 開発ガイド

- 回答は日本語で行う。
- イシュー駆動で小さく進める。1 イシュー 1 PR、main へは PR で入れる。
- SwiftUI / SwiftData / Swift Testing（`import Testing`）。データは端末の中だけ（通信・アカウントなし）。
- TDD: 失敗するユニットテストを 1 つ書く → 通す最小の実装 → 整える。ロジック（メーターの計算・週の切り替え・マイルールの段）は View から分けて純粋な型に置き、テストで守る。
- 余裕を測る元は「自分で付ける行動の 1 タップ」だけ。ヘルスケアやカレンダーは使わない（PO 判断 2026-12-19）。
- 日付をまたぐ計算（7 日の窓・週の始まり・月曜の振り返り）は、今日の日付を外から渡せる形にし、月末・年末をまたぐテストを書く。
- 仕様の元は docs/concept.md と docs/prototype.html。変えたら両方を直す。
- Xcode プロジェクトはフォルダ同期型。`app/YoyuMeter/`・`app/YoyuMeterTests/` にファイルを置けばターゲットに入るので、`project.pbxproj` は手で編集しない（2026-12-19）。
- `xcodebuild test` の後はシミュレータが落ちていることがある。`simctl install` / `launch` の前に `xcrun simctl boot <UDID>` と `xcrun simctl bootstatus <UDID> -b` を流す（2026-12-19）。
- CI や画面確認の実行を頼む前に、workflow の YAML が読めるか、端末名が一覧にあるか、テスト名が数字で始まっていないかを見る。Xcode の「build system has crashed」は Swift の書き間違いを隠していることがあるので、実行を重ねる前に直前に足したコードを読む（同じビルドエラーを追って 6 回失敗した。2026-12-22）。
