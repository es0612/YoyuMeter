import Foundation

/// メーターの計算に使う、1 タップの記録（SwiftData を使わずにテストできるようにプロトコルにしている）
protocol SignCheckRecord {
    var day: Date { get }
    var signID: UUID { get }
}

/// 7 日の帯の 1 日分
struct MeterDay: Equatable, Sendable {
    /// その日の 0 時
    let day: Date
    /// 帯に出す曜日（日〜土の 1 文字）
    let weekdayLabel: String
    /// サインが 1 つ以上できた日
    let isDone: Bool
}

/// 直近 7 日のメーター。今日の日付は外から渡す（`Date()` を読まない）。
enum MeterCalculator {
    /// メーターに使う日数
    static let windowDays = 7

    private static let weekdayLabels = ["日", "月", "火", "水", "木", "金", "土"]

    /// `today` を最後に、7 日前の翌日から今日までの 0 時（古い日 → 今日の順）
    static func window(endingOn today: Date, calendar: Calendar) -> [Date] {
        let end = calendar.startOfDay(for: today)
        return (0..<windowDays).reversed().compactMap { offset in
            calendar.date(byAdding: .day, value: -offset, to: end)
        }
    }

    /// 7 日の帯。その日のどれか 1 つのサインに記録があれば、できた日
    static func days<Record: SignCheckRecord>(checks: [Record], today: Date, calendar: Calendar) -> [MeterDay] {
        window(endingOn: today, calendar: calendar).map { day in
            MeterDay(
                day: day,
                weekdayLabel: weekdayLabel(for: day, calendar: calendar),
                isDone: checks.contains { calendar.isDate($0.day, inSameDayAs: day) }
            )
        }
    }

    /// メーター（%）= 直近 7 日のうち、サインが 1 つ以上できた日の割合（四捨五入）
    static func percentage<Record: SignCheckRecord>(checks: [Record], today: Date, calendar: Calendar) -> Int {
        let doneCount = days(checks: checks, today: today, calendar: calendar).filter(\.isDone).count
        return Int((Double(doneCount) / Double(windowDays) * 100).rounded())
    }

    /// その日にそのサインが付いているか
    static func isChecked<Record: SignCheckRecord>(signID: UUID, on day: Date, in checks: [Record], calendar: Calendar) -> Bool {
        checks.contains { $0.signID == signID && calendar.isDate($0.day, inSameDayAs: day) }
    }

    /// 曜日の 1 文字（端末の言語によらず日本語）
    static func weekdayLabel(for day: Date, calendar: Calendar) -> String {
        let weekday = calendar.component(.weekday, from: day) // 1 = 日曜
        return weekdayLabels[(weekday - 1) % weekdayLabels.count]
    }
}

/// サインの数の決まりと並べ替え
enum SignRoster {
    /// 決められるサインの数の上限
    static let maxSigns = 3

    /// 今 `currentCount` 個あるときに、もう 1 つ足せるか
    static func canAdd(currentCount: Int) -> Bool {
        currentCount < maxSigns
    }

    /// 名前の前後の空白を除く。空なら足せない（nil）
    static func cleanedName(_ name: String) -> String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    /// `List` の `onMove` と同じ動かし方（`destination` は動かす前の並びでの位置）
    static func moved<Element>(_ items: [Element], from source: IndexSet, to destination: Int) -> [Element] {
        let moving = source.sorted().map { items[$0] }
        var rest: [Element] = []
        var insertAt = destination
        for (index, item) in items.enumerated() where !source.contains(index) {
            rest.append(item)
        }
        insertAt -= source.filter { $0 < destination }.count
        insertAt = min(max(insertAt, 0), rest.count)
        rest.insert(contentsOf: moving, at: insertAt)
        return rest
    }
}
