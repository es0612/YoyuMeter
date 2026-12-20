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

/// SwiftData を使わない 1 タップの記録
private struct StubCheck: SignCheckRecord {
    let day: Date
    let signID: UUID
}

private let morning = UUID()
private let walk = UUID()

private func checks(on dates: [Date], sign: UUID = morning) -> [StubCheck] {
    dates.map { StubCheck(day: tokyo.startOfDay(for: $0), signID: sign) }
}

struct MeterWindowTests {
    @Test func 窓は今日を最後に7日分_古い日から並ぶ() {
        let window = MeterCalculator.window(endingOn: day(2026, 12, 21, hour: 7), calendar: tokyo)
        #expect(window.count == 7)
        #expect(window.first == day(2026, 12, 15))
        #expect(window.last == day(2026, 12, 21))
    }

    @Test func 帯には曜日が付く() {
        let labels = MeterCalculator.days(checks: [StubCheck](), today: day(2026, 12, 21), calendar: tokyo).map(\.weekdayLabel)
        #expect(labels == ["火", "水", "木", "金", "土", "日", "月"])
    }

    @Test func 何も付けていなければ0パーセント() {
        #expect(MeterCalculator.percentage(checks: [StubCheck](), today: day(2026, 12, 21), calendar: tokyo) == 0)
    }

    @Test func 毎日付けていれば100パーセント() {
        let all = MeterCalculator.window(endingOn: day(2026, 12, 21), calendar: tokyo)
        #expect(MeterCalculator.percentage(checks: checks(on: all), today: day(2026, 12, 21), calendar: tokyo) == 100)
    }

    @Test func 付け忘れの日はできていない日として数え_割合は四捨五入() {
        // 7 日のうち 12/15・12/18・12/21 の 3 日だけ付けた → 3 / 7 = 42.9% → 43
        let done = [day(2026, 12, 15), day(2026, 12, 18), day(2026, 12, 21, hour: 6)]
        let today = day(2026, 12, 21, hour: 22)
        #expect(MeterCalculator.percentage(checks: checks(on: done), today: today, calendar: tokyo) == 43)
        let band = MeterCalculator.days(checks: checks(on: done), today: today, calendar: tokyo).map(\.isDone)
        #expect(band == [true, false, false, true, false, false, true])
    }

    @Test func 同じ日に2つのサインができても1日と数える() {
        let today = day(2026, 12, 21)
        let both = checks(on: [today], sign: morning) + checks(on: [today], sign: walk)
        #expect(MeterCalculator.percentage(checks: both, today: today, calendar: tokyo) == 14) // 1 / 7
    }

    @Test func 窓の外の記録は数えない() {
        // 7 日前（12/14）と明日（12/22）
        let outside = checks(on: [day(2026, 12, 14), day(2026, 12, 22)])
        #expect(MeterCalculator.percentage(checks: outside, today: day(2026, 12, 21), calendar: tokyo) == 0)
    }

    @Test func 月末をまたぐ() {
        let today = day(2026, 12, 3)
        let window = MeterCalculator.window(endingOn: today, calendar: tokyo)
        #expect(window.first == day(2026, 11, 27))
        let done = checks(on: [day(2026, 11, 29), day(2026, 11, 30), day(2026, 12, 1), day(2026, 12, 3)])
        #expect(MeterCalculator.percentage(checks: done, today: today, calendar: tokyo) == 57) // 4 / 7
    }

    @Test func 年末をまたぐ() {
        let today = day(2027, 1, 2)
        let window = MeterCalculator.window(endingOn: today, calendar: tokyo)
        #expect(window == [day(2026, 12, 27), day(2026, 12, 28), day(2026, 12, 29), day(2026, 12, 30),
                           day(2026, 12, 31), day(2027, 1, 1), day(2027, 1, 2)])
        let done = checks(on: [day(2026, 12, 26), day(2026, 12, 31), day(2027, 1, 1)])
        // 12/26 は窓の外 → 2 / 7
        #expect(MeterCalculator.percentage(checks: done, today: today, calendar: tokyo) == 29)
    }

    @Test func 二月の終わりをまたぐ() {
        let window = MeterCalculator.window(endingOn: day(2027, 3, 1), calendar: tokyo)
        #expect(window.first == day(2027, 2, 23))
        #expect(window[5] == day(2027, 2, 28))
    }

    @Test func 今日の付け外しはサインごと() {
        let today = day(2026, 12, 21, hour: 8)
        let records = checks(on: [day(2026, 12, 21)], sign: morning) + checks(on: [day(2026, 12, 20)], sign: walk)
        #expect(MeterCalculator.isChecked(signID: morning, on: today, in: records, calendar: tokyo))
        #expect(MeterCalculator.isChecked(signID: walk, on: today, in: records, calendar: tokyo) == false)
    }
}

struct SignRosterTests {
    @Test func サインは3個まで() {
        #expect(SignRoster.canAdd(currentCount: 0))
        #expect(SignRoster.canAdd(currentCount: 2))
        #expect(SignRoster.canAdd(currentCount: 3) == false)
    }

    @Test func 空の名前は足せず_前後の空白は除く() {
        #expect(SignRoster.cleanedName("  朝活 ") == "朝活")
        #expect(SignRoster.cleanedName(" \n") == nil)
        #expect(SignRoster.cleanedName("") == nil)
    }

    @Test func 並べ替えはListのonMoveと同じ動き() {
        let items = ["朝活", "早起き", "散歩"]
        // 先頭を最後へ（destination は動かす前の並びでの位置）
        #expect(SignRoster.moved(items, from: IndexSet(integer: 0), to: 3) == ["早起き", "散歩", "朝活"])
        // 最後を先頭へ
        #expect(SignRoster.moved(items, from: IndexSet(integer: 2), to: 0) == ["散歩", "朝活", "早起き"])
        // 真ん中を 1 つ下へ
        #expect(SignRoster.moved(items, from: IndexSet(integer: 1), to: 3) == ["朝活", "散歩", "早起き"])
        // 動かさない
        #expect(SignRoster.moved(items, from: IndexSet(integer: 1), to: 1) == items)
    }

    @Test func サインのモデルは名前と並び順を持つ() {
        let sign = Sign(name: "朝活", sortOrder: 0)
        #expect(sign.name == "朝活")
        #expect(sign.sortOrder == 0)
        let check = SignCheck(day: day(2026, 12, 21), signID: sign.id)
        #expect(MeterCalculator.isChecked(signID: sign.id, on: day(2026, 12, 21, hour: 9), in: [check], calendar: tokyo))
    }
}
