import Foundation

/// 「今週やめる」の記録（SwiftData を使わずにテストできるようにプロトコルにしている）
protocol QuitRecording {
    /// その週の月曜の 0 時
    var weekStart: Date { get }
    var itemName: String { get }
}

/// 先週やめたものと、その週のメーターの前後
struct QuitReview: Equatable, Sendable {
    let itemName: String
    /// やめる週が始まる前の日（日曜）までの 7 日のメーター（%）
    let meterBefore: Int
    /// やめた週の最後の日（日曜）までの 7 日のメーター（%）
    let meterAfter: Int
}

/// 「今週やめる 1 つ」の計算。今日の日付は外から渡す（`Date()` を読まない）。
enum QuitWeekCalculator {
    /// 案内を出すかを見る日数（今日を含む直近の日数）
    static let lookbackDays = 5
    /// この日数以上サインができていなければ、やめる 1 つを案内する
    static let missedDaysThreshold = 4

    // MARK: 案内

    /// 直近 `lookbackDays` 日（今日を含む）のうち、サインが 1 つもできていない日の数
    static func missedDays<Record: SignCheckRecord>(checks: [Record], today: Date, calendar: Calendar) -> Int {
        let end = calendar.startOfDay(for: today)
        let days = (0..<lookbackDays).compactMap { calendar.date(byAdding: .day, value: -$0, to: end) }
        return days.filter { day in
            !checks.contains { calendar.isDate($0.day, inSameDayAs: day) }
        }.count
    }

    /// メーターが下がっていて、やめる 1 つを案内するか。
    /// 付け始めて `lookbackDays` 日たつまでは、記録が無いだけなので案内しない。
    /// `trackingSince` はいちばん古いサインを作った日時。サインが 1 つも無ければ nil で、案内しない
    static func shouldSuggest<Record: SignCheckRecord>(
        checks: [Record],
        trackingSince: Date?,
        today: Date,
        calendar: Calendar
    ) -> Bool {
        let end = calendar.startOfDay(for: today)
        guard let trackingSince,
              let firstDay = calendar.date(byAdding: .day, value: -(lookbackDays - 1), to: end),
              calendar.startOfDay(for: trackingSince) <= firstDay else { return false }
        return missedDays(checks: checks, today: today, calendar: calendar) >= missedDaysThreshold
    }

    /// サインが続かず、今週やめる 1 つもまだ選んでいないか（最初の画面の知らせに使う）。
    /// 「やめる」の画面の案内と同じ `shouldSuggest` で決める
    static func needsChoice<Quit: QuitRecording, Check: SignCheckRecord>(
        quits: [Quit],
        checks: [Check],
        trackingSince: Date?,
        today: Date,
        calendar: Calendar
    ) -> Bool {
        currentQuit(in: quits, today: today, calendar: calendar) == nil
            && shouldSuggest(checks: checks, trackingSince: trackingSince, today: today, calendar: calendar)
    }

    // MARK: 週

    /// `date` を含む週の月曜の 0 時（端末の「週の始まり」の設定によらず月曜）
    static func weekStart(for date: Date, calendar: Calendar) -> Date {
        let day = calendar.startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: day) // 1 = 日曜, 2 = 月曜
        let daysSinceMonday = (weekday + 5) % 7
        return calendar.date(byAdding: .day, value: -daysSinceMonday, to: day) ?? day
    }

    /// 今週の「やめる」。無ければ nil（月曜になると次の週なので出なくなる）
    static func currentQuit<Record: QuitRecording>(in records: [Record], today: Date, calendar: Calendar) -> Record? {
        let start = weekStart(for: today, calendar: calendar)
        return records.first { calendar.isDate($0.weekStart, inSameDayAs: start) }
    }

    /// 先週の「やめる」と、その週のメーターの前後。先週に選んでいなければ nil。
    /// 今週のあいだ（月曜から日曜まで）見せる。
    static func lastWeekReview<Quit: QuitRecording, Check: SignCheckRecord>(
        quits: [Quit],
        checks: [Check],
        today: Date,
        calendar: Calendar
    ) -> QuitReview? {
        let thisWeek = weekStart(for: today, calendar: calendar)
        guard let lastWeek = calendar.date(byAdding: .day, value: -7, to: thisWeek),
              let quit = quits.first(where: { calendar.isDate($0.weekStart, inSameDayAs: lastWeek) }),
              let dayBefore = calendar.date(byAdding: .day, value: -1, to: lastWeek),
              let lastDay = calendar.date(byAdding: .day, value: 6, to: lastWeek) else { return nil }
        return QuitReview(
            itemName: quit.itemName,
            meterBefore: MeterCalculator.percentage(checks: checks, today: dayBefore, calendar: calendar),
            meterAfter: MeterCalculator.percentage(checks: checks, today: lastDay, calendar: calendar)
        )
    }

    /// 表示する一言（例「今週は 夜のメール返信 をやめる」）
    static func currentQuitMessage(itemName: String) -> String {
        "今週は \(itemName) をやめる"
    }
}
