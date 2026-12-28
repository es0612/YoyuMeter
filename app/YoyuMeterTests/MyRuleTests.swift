import Foundation
import SwiftData
import Testing
@testable import YoyuMeter

struct YoyuLevelTests {
    @Test func 境目ちょうどは上の段になる() {
        #expect(YoyuLevel.level(forPercentage: YoyuLevel.ampleMinimum) == .ample)
        #expect(YoyuLevel.level(forPercentage: YoyuLevel.ampleMinimum - 1) == .normal)
        #expect(YoyuLevel.level(forPercentage: YoyuLevel.normalMinimum) == .normal)
        #expect(YoyuLevel.level(forPercentage: YoyuLevel.normalMinimum - 1) == .low)
    }

    @Test func メーターの両端() {
        #expect(YoyuLevel.level(forPercentage: 0) == .low)
        #expect(YoyuLevel.level(forPercentage: 100) == .ample)
    }

    @Test func できた日の数ごとの段() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        // 年をまたぐ 7 日
        let today = calendar.date(from: DateComponents(year: 2027, month: 1, day: 2))!
        let window = MeterCalculator.window(endingOn: today, calendar: calendar)
        let levels = (0 ... 7).map { count in
            let checks = window.prefix(count).map { SignCheck(day: $0, signID: UUID()) }
            return YoyuLevel.level(
                forPercentage: MeterCalculator.percentage(checks: checks, today: today, calendar: calendar)
            )
        }
        #expect(levels == [.low, .low, .low, .low, .normal, .ample, .ample, .ample])
    }

    @Test func 今日の余裕の一言() {
        #expect(YoyuLevel.todayMessage(percentage: 43) == "7 日で 43%。今日は「低い」")
        #expect(YoyuLevel.todayMessage(percentage: 57) == "7 日で 57%。今日は「ふつう」")
        #expect(YoyuLevel.todayMessage(percentage: 71) == "7 日で 71%。今日は「余裕あり」")
    }
}

@MainActor
struct MyRuleModelTests {
    @Test func 保存したルールから段ごとの文を出す() throws {
        let container = try ModelContainer(for: MyRule.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        context.insert(MyRule(
            name: "夜の作業",
            ampleText: "23 時まで",
            normalText: "22 時まで",
            lowText: "今日はしない",
            sortOrder: 0
        ))
        try context.save()

        let rule = try #require(try context.fetch(FetchDescriptor<MyRule>()).first)
        #expect(rule.name == "夜の作業")
        #expect(rule.text(for: .ample) == "23 時まで")
        #expect(rule.text(for: .normal) == "22 時まで")
        #expect(rule.text(for: .low) == "今日はしない")
    }
}
