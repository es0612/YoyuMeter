import Foundation

/// きのうの分として付けたばかりの 1 件。押し間違いを取り消せるように、画面にいるあいだだけ覚えておく（#35）
struct YesterdayAddition: Equatable, Sendable {
    let signID: UUID
    /// 付けた日（きのう）の 0 時
    let day: Date
}

/// 付け忘れたきのうの分を、次の朝に付けられるようにする（#22 の案 (a)）。
/// 過去を広く直せるようにはせず、きのう 1 日だけ、記録が 1 つも無いときに限る。
enum YesterdayCatchUp {
    /// 行が入れ替わった直後に、タップを受け付けない長さ。すばやく 2 回押したとき、2 回目が
    /// 同じ場所に来た「取り消す」やほかのボタンに当たらないようにする（間隔は 0.3〜0.5 秒ほど）
    static let settleTime = Duration.milliseconds(600)

    /// きのうの分を付ける行を出す日。出さないときは nil
    /// - Parameters:
    ///   - trackingSince: いちばん古いサインを作った時刻。サインが無ければ nil
    static func dayToOffer<Record: SignCheckRecord>(
        checks: [Record],
        trackingSince: Date?,
        today: Date,
        calendar: Calendar
    ) -> Date? {
        guard let trackingSince,
              let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: today))
        else { return nil }
        // サインを作った日より前の日には出さない
        guard calendar.startOfDay(for: trackingSince) <= yesterday else { return nil }
        let hasRecord = checks.contains { calendar.isDate($0.day, inSameDayAs: yesterday) }
        return hasRecord ? nil : yesterday
    }

    /// 「取り消す」を出す 1 件。出さないときは nil。
    /// 日付が変わって「きのう」ではなくなったときと、記録がもう無いとき（サインごと消した）は出さない
    static func additionToUndo<Record: SignCheckRecord>(
        _ addition: YesterdayAddition?,
        checks: [Record],
        today: Date,
        calendar: Calendar
    ) -> YesterdayAddition? {
        guard let addition,
              let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: today)),
              calendar.isDate(addition.day, inSameDayAs: yesterday),
              MeterCalculator.isChecked(signID: addition.signID, on: yesterday, in: checks, calendar: calendar)
        else { return nil }
        return addition
    }
}
