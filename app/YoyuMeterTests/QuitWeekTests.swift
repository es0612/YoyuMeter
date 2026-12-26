import Foundation
import SwiftData
import Testing
@testable import YoyuMeter

private let tokyo: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    return calendar
}()

private func day(_ year: Int, _ month: Int, _ day: Int, hour: Int = 0) -> Date {
    tokyo.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
}

private struct StubCheck: SignCheckRecord {
    let day: Date
    let signID: UUID
}

private struct StubQuit: QuitRecording {
    let weekStart: Date
    let itemName: String
}

private let morning = UUID()

private func checks(on dates: [Date]) -> [StubCheck] {
    dates.map { StubCheck(day: tokyo.startOfDay(for: $0), signID: morning) }
}

// MARK: - 案内の閾値

struct QuitSuggestionTests {
    @Test func 閾値は直近5日のうち4日() {
        #expect(QuitWeekCalculator.lookbackDays == 5)
        #expect(QuitWeekCalculator.missedDaysThreshold == 4)
    }

    @Test func 直近5日で4日できていなければ案内する() {
        // 12/17〜12/21 のうち、できたのは 12/19 だけ
        let today = day(2026, 12, 21, hour: 7)
        let records = checks(on: [day(2026, 12, 19)])
        #expect(QuitWeekCalculator.missedDays(checks: records, today: today, calendar: tokyo) == 4)
        #expect(QuitWeekCalculator.shouldSuggest(checks: records, trackingSince: day(2026, 12, 1), today: today, calendar: tokyo))
    }

    @Test func できていない日が3日なら案内しない() {
        let today = day(2026, 12, 21, hour: 7)
        let records = checks(on: [day(2026, 12, 19), day(2026, 12, 20)])
        #expect(QuitWeekCalculator.missedDays(checks: records, today: today, calendar: tokyo) == 3)
        #expect(!QuitWeekCalculator.shouldSuggest(checks: records, trackingSince: day(2026, 12, 1), today: today, calendar: tokyo))
    }

    @Test func 直近5日より前の記録は数えない() {
        // 12/16 は直近 5 日（12/17〜12/21）の外
        let today = day(2026, 12, 21, hour: 7)
        let records = checks(on: [day(2026, 12, 16)])
        #expect(QuitWeekCalculator.missedDays(checks: records, today: today, calendar: tokyo) == 5)
    }

    @Test func 月をまたいでも直近5日で数える() {
        // 2027-01-02 の直近 5 日は 12/29〜1/2
        let today = day(2027, 1, 2, hour: 7)
        let records = checks(on: [day(2026, 12, 29), day(2026, 12, 28)])
        #expect(QuitWeekCalculator.missedDays(checks: records, today: today, calendar: tokyo) == 4)
    }

    @Test func サインを作ったその日は_付けても付けなくても案内しない() {
        let today = day(2026, 12, 21, hour: 7)
        let since = day(2026, 12, 21, hour: 6)
        #expect(!QuitWeekCalculator.shouldSuggest(checks: [StubCheck](), trackingSince: since, today: today, calendar: tokyo))
        #expect(!QuitWeekCalculator.shouldSuggest(checks: checks(on: [today]), trackingSince: since, today: today, calendar: tokyo))
    }

    @Test func 使い始めて4日目までは案内せず_5日目から案内する() {
        // 年をまたぐ。2027-01-02 から見て 12/30 は 4 日目、12/29 は 5 日目
        let today = day(2027, 1, 2, hour: 7)
        let none = [StubCheck]()
        #expect(!QuitWeekCalculator.shouldSuggest(checks: none, trackingSince: day(2026, 12, 30, hour: 0), today: today, calendar: tokyo))
        #expect(QuitWeekCalculator.shouldSuggest(checks: none, trackingSince: day(2026, 12, 29, hour: 22), today: today, calendar: tokyo))
    }

    @Test func サインが1つも無ければ案内しない() {
        let today = day(2026, 12, 21, hour: 7)
        #expect(!QuitWeekCalculator.shouldSuggest(checks: [StubCheck](), trackingSince: nil, today: today, calendar: tokyo))
    }
}

// MARK: - 最初の画面の知らせ

struct QuitNoticeTests {
    // 12/29〜1/2 の 5 日のうち、できたのは 12/29 だけ。週の月曜は 12/28
    private let today = day(2027, 1, 2, hour: 7)
    private let records = checks(on: [day(2026, 12, 29)])

    private func needsChoice(quits: [StubQuit] = [], checks: [StubCheck], since: Date?) -> Bool {
        QuitWeekCalculator.needsChoice(quits: quits, checks: checks, trackingSince: since, today: today, calendar: tokyo)
    }

    @Test func サインが続いていなくて_今週まだ選んでいなければ知らせる() {
        #expect(needsChoice(checks: records, since: day(2026, 12, 1)))
    }

    @Test func 今週もう選んでいれば知らせず_先週の分だけなら知らせる() {
        let thisWeek = StubQuit(weekStart: day(2026, 12, 28), itemName: "夜のメール返信")
        let lastWeek = StubQuit(weekStart: day(2026, 12, 21), itemName: "夜のメール返信")
        #expect(!needsChoice(quits: [thisWeek], checks: records, since: day(2026, 12, 1)))
        #expect(needsChoice(quits: [lastWeek], checks: records, since: day(2026, 12, 1)))
    }

    @Test func サインが続いていれば知らせない() {
        let kept = checks(on: [day(2026, 12, 31), day(2027, 1, 1)])
        #expect(!needsChoice(checks: kept, since: day(2026, 12, 1)))
    }

    @Test func 付け始めて5日たつまでは知らせない() {
        #expect(!needsChoice(checks: [], since: nil))
        #expect(!needsChoice(checks: [], since: day(2026, 12, 30, hour: 8))) // 4 日目
        #expect(needsChoice(checks: [], since: day(2026, 12, 29, hour: 22))) // 5 日目
    }
}

// MARK: - 週の切り替え

struct QuitWeekBoundaryTests {
    @Test func 週は月曜から始まる() {
        #expect(QuitWeekCalculator.weekStart(for: day(2026, 12, 21, hour: 7), calendar: tokyo) == day(2026, 12, 21)) // 月
        #expect(QuitWeekCalculator.weekStart(for: day(2026, 12, 23, hour: 22), calendar: tokyo) == day(2026, 12, 21)) // 水
        #expect(QuitWeekCalculator.weekStart(for: day(2026, 12, 27, hour: 23), calendar: tokyo) == day(2026, 12, 21)) // 日
    }

    @Test func 年末をまたぐ週は前の年の月曜から始まる() {
        // 2026-12-28 (月) 〜 2027-01-03 (日)
        #expect(QuitWeekCalculator.weekStart(for: day(2026, 12, 31), calendar: tokyo) == day(2026, 12, 28))
        #expect(QuitWeekCalculator.weekStart(for: day(2027, 1, 3, hour: 23), calendar: tokyo) == day(2026, 12, 28))
        #expect(QuitWeekCalculator.weekStart(for: day(2027, 1, 4), calendar: tokyo) == day(2027, 1, 4))
    }

    @Test func 端末の週の始まりが日曜でも月曜で数える() {
        var sundayFirst = tokyo
        sundayFirst.firstWeekday = 1
        #expect(QuitWeekCalculator.weekStart(for: day(2026, 12, 27), calendar: sundayFirst) == day(2026, 12, 21))
    }

    @Test func 今週のやめるは日曜まで出て_月曜には出ない() {
        let quits = [StubQuit(weekStart: day(2026, 12, 28), itemName: "夜のメール返信")]
        #expect(QuitWeekCalculator.currentQuit(in: quits, today: day(2026, 12, 28, hour: 7), calendar: tokyo)?.itemName == "夜のメール返信")
        #expect(QuitWeekCalculator.currentQuit(in: quits, today: day(2027, 1, 3, hour: 23), calendar: tokyo)?.itemName == "夜のメール返信")
        #expect(QuitWeekCalculator.currentQuit(in: quits, today: day(2027, 1, 4, hour: 7), calendar: tokyo) == nil)
    }

    @Test func 一言は今週は何々をやめる() {
        #expect(QuitWeekCalculator.currentQuitMessage(itemName: "夜のメール返信") == "今週は 夜のメール返信 をやめる")
    }
}

// MARK: - 翌週の振り返り

struct QuitReviewTests {
    @Test func 翌週は先週やめたものとメーターの前後を出す() {
        // 12/28 の週に「夜のメール返信」をやめた。前の 7 日（12/21〜12/27）はできた日 1 日、
        // やめた週（12/28〜1/3）は 5 日できた
        let quits = [StubQuit(weekStart: day(2026, 12, 28), itemName: "夜のメール返信")]
        let records = checks(on: [
            day(2026, 12, 22),
            day(2026, 12, 29), day(2026, 12, 30), day(2026, 12, 31), day(2027, 1, 2), day(2027, 1, 3)
        ])

        let review = QuitWeekCalculator.lastWeekReview(quits: quits, checks: records, today: day(2027, 1, 4, hour: 7), calendar: tokyo)

        #expect(review == QuitReview(itemName: "夜のメール返信", meterBefore: 14, meterAfter: 71))
    }

    @Test func 翌週のあいだは出て_その次の週には出ない() {
        let quits = [StubQuit(weekStart: day(2026, 12, 28), itemName: "夜のメール返信")]
        #expect(QuitWeekCalculator.lastWeekReview(quits: quits, checks: [StubCheck](), today: day(2027, 1, 10, hour: 23), calendar: tokyo) != nil)
        #expect(QuitWeekCalculator.lastWeekReview(quits: quits, checks: [StubCheck](), today: day(2027, 1, 11, hour: 7), calendar: tokyo) == nil)
    }

    @Test func やめた週のうちは振り返りを出さない() {
        let quits = [StubQuit(weekStart: day(2026, 12, 28), itemName: "夜のメール返信")]
        #expect(QuitWeekCalculator.lastWeekReview(quits: quits, checks: [StubCheck](), today: day(2026, 12, 30), calendar: tokyo) == nil)
    }
}

// MARK: - 選ぶ（SwiftData はメモリの中だけ）

@MainActor
struct QuitChooserTests {
    private func makeContext() throws -> (ModelContainer, ModelContext) {
        let container = try ModelContainer(
            for: Sign.self, SignCheck.self, BusyItem.self, QuitRecord.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        return (container, container.mainContext)
    }

    @Test func 選ぶと今週の記録ができる() throws {
        let (container, context) = try makeContext()
        _ = container
        let item = BusyItem(name: "夜のメール返信", frequencyNote: "ほぼ毎日", sortOrder: 0)
        context.insert(item)

        try QuitChooser.choose(item, today: day(2026, 12, 30, hour: 7), calendar: tokyo, context: context)

        let records = try context.fetch(FetchDescriptor<QuitRecord>())
        #expect(records.count == 1)
        #expect(records.first?.weekStart == day(2026, 12, 28))
        #expect(records.first?.itemName == "夜のメール返信")
    }

    @Test func 同じ週に選び直すと上書きし_記録は1つのまま() throws {
        let (container, context) = try makeContext()
        _ = container
        let mail = BusyItem(name: "夜のメール返信", sortOrder: 0)
        let drama = BusyItem(name: "寝る前のドラマ", sortOrder: 1)
        context.insert(mail)
        context.insert(drama)

        try QuitChooser.choose(mail, today: day(2026, 12, 28, hour: 7), calendar: tokyo, context: context)
        try QuitChooser.choose(drama, today: day(2027, 1, 2, hour: 7), calendar: tokyo, context: context)

        let records = try context.fetch(FetchDescriptor<QuitRecord>())
        #expect(records.count == 1)
        #expect(records.first?.itemName == "寝る前のドラマ")
    }

    @Test func 次の週に選ぶと別の記録になる() throws {
        let (container, context) = try makeContext()
        _ = container
        let mail = BusyItem(name: "夜のメール返信", sortOrder: 0)
        context.insert(mail)

        try QuitChooser.choose(mail, today: day(2027, 1, 3, hour: 7), calendar: tokyo, context: context)
        try QuitChooser.choose(mail, today: day(2027, 1, 4, hour: 7), calendar: tokyo, context: context)

        let records = try context.fetch(FetchDescriptor<QuitRecord>())
        #expect(records.count == 2)
    }
}
