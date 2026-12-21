import SwiftData
import SwiftUI
import XCTest
@testable import YoyuMeter

/// 一時の確認用（PR #8 の画面のスクショ。リポには入れない）
@MainActor
final class ZZSimCheckTests: XCTestCase {
    private let calendar = Calendar.current

    private func make(checkedDaysAgo: [Int] = [], quitThisWeek: Bool = false, quitLastWeek: Bool = false) throws -> ModelContainer {
        let container = try ModelContainer(
            for: Sign.self, SignCheck.self, BusyItem.self, QuitRecord.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        let sign = Sign(name: "朝活", sortOrder: 0)
        context.insert(sign)
        let today = calendar.startOfDay(for: .now)
        for ago in checkedDaysAgo {
            context.insert(SignCheck(day: calendar.date(byAdding: .day, value: -ago, to: today)!, signID: sign.id))
        }
        let mail = BusyItem(name: "夜のメール返信", frequencyNote: "ほぼ毎日", sortOrder: 0)
        let drama = BusyItem(name: "寝る前のドラマ", frequencyNote: "週 3", sortOrder: 1)
        context.insert(mail)
        context.insert(drama)
        let thisWeek = QuitWeekCalculator.weekStart(for: .now, calendar: calendar)
        if quitThisWeek {
            context.insert(QuitRecord(weekStart: thisWeek, itemName: mail.name, itemID: mail.id, chosenAt: .now))
        }
        if quitLastWeek {
            let lastWeek = calendar.date(byAdding: .day, value: -7, to: thisWeek)!
            context.insert(QuitRecord(weekStart: lastWeek, itemName: drama.name, itemID: drama.id, chosenAt: lastWeek))
        }
        try context.save()
        return container
    }

    func test01_suggest() throws {
        SimSnapshot.capture("yoyu-01-suggest", in: self, SignsView().modelContainer(try make(checkedDaysAgo: [3])))
    }

    func test02_currentQuit() throws {
        SimSnapshot.capture("yoyu-02-current", in: self, SignsView().modelContainer(try make(checkedDaysAgo: [3], quitThisWeek: true)))
    }

    func test03_review() throws {
        SimSnapshot.capture("yoyu-03-review", in: self, SignsView().modelContainer(try make(checkedDaysAgo: [0, 1, 2, 8, 9, 10, 11, 12], quitLastWeek: true)))
    }

    func test04_busyItems() throws {
        SimSnapshot.capture("yoyu-04-busy", in: self, NavigationStack { BusyItemsView(today: .now, calendar: calendar) }.modelContainer(try make()))
    }

    func test05_busyItemsXXXL() throws {
        SimSnapshot.capture("yoyu-05-busy-xxxl", in: self, NavigationStack { BusyItemsView(today: .now, calendar: calendar) }
            .environment(\.dynamicTypeSize, .xxxLarge).modelContainer(try make()))
    }
}
