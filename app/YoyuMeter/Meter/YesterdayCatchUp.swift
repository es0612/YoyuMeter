import Foundation

/// 付け忘れたきのうの分を、次の朝に付けられるようにする（#22 の案 (a)）。
/// 過去を広く直せるようにはせず、きのう 1 日だけ、記録が 1 つも無いときに限る。
enum YesterdayCatchUp {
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
}
