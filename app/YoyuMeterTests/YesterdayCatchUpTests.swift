import Foundation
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

/// #22: きのうの分を後から付ける
struct YesterdayCatchUpTests {
    private let sign = UUID()

    private func offer(today: Date, checkedDays: [Date] = [], since: Date? = day(2026, 12, 1)) -> Date? {
        YesterdayCatchUp.dayToOffer(
            checks: checkedDays.map { StubCheck(day: tokyo.startOfDay(for: $0), signID: sign) },
            trackingSince: since,
            today: today,
            calendar: tokyo
        )
    }

    @Test func きのうの記録が無ければ_きのうを出す() {
        #expect(offer(today: day(2026, 12, 28, hour: 7)) == day(2026, 12, 27))
    }

    @Test func きのうの記録があれば出さない() {
        #expect(offer(today: day(2026, 12, 28, hour: 7), checkedDays: [day(2026, 12, 27, hour: 21)]) == nil)
    }

    @Test func おとといだけ記録があっても_きのうを出す() {
        #expect(offer(today: day(2026, 12, 28, hour: 7), checkedDays: [day(2026, 12, 26)]) == day(2026, 12, 27))
    }

    @Test func サインを作った日より前には出さない() {
        // きょう作ったサインには、きのうの分は無い
        #expect(offer(today: day(2026, 12, 28, hour: 7), since: day(2026, 12, 28, hour: 6)) == nil)
        // きのう作ったなら、きのうの分は付けられる
        #expect(offer(today: day(2026, 12, 28, hour: 7), since: day(2026, 12, 27, hour: 22)) == day(2026, 12, 27))
    }

    @Test func サインが無ければ出さない() {
        #expect(offer(today: day(2026, 12, 28), since: nil) == nil)
    }

    @Test func 月初と年始は前の月_前の年のきのうになる() {
        #expect(offer(today: day(2027, 3, 1, hour: 7), since: day(2027, 1, 1)) == day(2027, 2, 28))
        #expect(offer(today: day(2027, 1, 1, hour: 7)) == day(2026, 12, 31))
    }
}

/// #35: きのうの分の押し間違いを、付けた直後だけ取り消す
struct YesterdayUndoTests {
    private let sign = UUID()

    private func check(_ date: Date, sign: UUID? = nil) -> StubCheck {
        StubCheck(day: tokyo.startOfDay(for: date), signID: sign ?? self.sign)
    }

    private func undo(_ added: Date?, checks: [StubCheck], today: Date) -> YesterdayAddition? {
        YesterdayCatchUp.additionToUndo(
            added.map { YesterdayAddition(signID: sign, day: $0) },
            checks: checks,
            today: today,
            calendar: tokyo
        )
    }

    @Test func きのうの分を付けた直後は取り消せる() {
        let yesterday = day(2026, 12, 27)
        #expect(
            undo(yesterday, checks: [check(yesterday)], today: day(2026, 12, 28, hour: 7))
                == YesterdayAddition(signID: sign, day: yesterday)
        )
    }

    @Test func 付けていなければ出さない() {
        // 前からきのうの記録があっても、この画面で付けたのでなければ出さない
        #expect(undo(nil, checks: [check(day(2026, 12, 27))], today: day(2026, 12, 28, hour: 7)) == nil)
    }

    @Test func 取り消すと消えて_付ける欄がまた出る() {
        let today = day(2026, 12, 28, hour: 7)
        let yesterday = day(2026, 12, 27)
        // きょうの分は付けたまま、きのうの 1 件だけが無くなった
        let checks = [check(today)]
        #expect(undo(yesterday, checks: checks, today: today) == nil)
        #expect(
            YesterdayCatchUp.dayToOffer(
                checks: checks,
                trackingSince: day(2026, 12, 1),
                today: today,
                calendar: tokyo
            ) == yesterday
        )
    }

    @Test func ほかのサインの記録だけが残っていても出さない() {
        let yesterday = day(2026, 12, 27)
        #expect(undo(yesterday, checks: [check(yesterday, sign: UUID())], today: day(2026, 12, 28, hour: 7)) == nil)
    }

    @Test(arguments: [
        (day(2026, 12, 27), day(2026, 12, 28, hour: 23), day(2026, 12, 29)),
        (day(2027, 2, 28), day(2027, 3, 1, hour: 23), day(2027, 3, 2)),
        (day(2026, 12, 31), day(2027, 1, 1, hour: 23), day(2027, 1, 2)),
    ])
    func 日付が変わったら出さない(added: Date, sameDay: Date, nextDay: Date) {
        #expect(undo(added, checks: [check(added)], today: sameDay) != nil)
        #expect(undo(added, checks: [check(added)], today: nextDay) == nil)
    }
}
