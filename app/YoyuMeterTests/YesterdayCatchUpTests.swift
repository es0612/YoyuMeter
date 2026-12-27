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
