import Foundation
import SwiftData
import Testing
@testable import YoyuMeter

private let tokyo: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    return calendar
}()

private func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
    tokyo.date(from: DateComponents(year: year, month: month, day: day))!
}

struct SignRenameCheckTests {
    @Test func 前後の空白を除いた名前に直せる() {
        #expect(SignEditing.checkName(" 朝に 10 分書く ", others: ["早起き"]) == .ok("朝に 10 分書く"))
        #expect(SignRenameCheck.ok("朝活").message == nil)
    }

    @Test func 空の名前は断る() {
        #expect(SignEditing.checkName("", others: []) == .empty)
        #expect(SignEditing.checkName(" \n", others: ["早起き"]) == .empty)
    }

    @Test func ほかのサインと同じ名前は_空白の違いがあっても断る() {
        #expect(SignEditing.checkName("早起き", others: ["早起き", "散歩"]) == .duplicate)
        #expect(SignEditing.checkName(" 早起き ", others: ["早起き"]) == .duplicate)
        #expect(SignRenameCheck.duplicate.message == "ほかのサインと同じ名前です")
    }

    @Test func 自分と同じ名前のままでも保存できる() {
        let sign = Sign(name: "朝活", sortOrder: 0)
        #expect(SignEditing.rename(sign, to: "朝活", among: [sign]))
        #expect(sign.name == "朝活")
    }
}

/// 記録のある 2 つのサイン（朝活: 12/30・1/2、早起き: 1/2）で確かめる。今日は 1/3
@MainActor
struct SignEditingWithSwiftDataTests {
    @MainActor
    private struct Fixture {
        let container: ModelContainer
        let morning: Sign
        let early: Sign
        var context: ModelContext { container.mainContext }

        func signs() throws -> [Sign] { try context.fetch(FetchDescriptor<Sign>(sortBy: [SortDescriptor(\.sortOrder)])) }
        func checks() throws -> [SignCheck] { try context.fetch(FetchDescriptor<SignCheck>()) }
        func percentage() throws -> Int {
            MeterCalculator.percentage(checks: try checks(), today: day(2027, 1, 3), calendar: tokyo)
        }
    }

    private func makeFixture() throws -> Fixture {
        let container = try ModelContainer(
            for: Sign.self, SignCheck.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let morning = Sign(name: "朝活", sortOrder: 0)
        let early = Sign(name: "早起き", sortOrder: 1)
        let context = container.mainContext
        context.insert(morning)
        context.insert(early)
        context.insert(SignCheck(day: day(2026, 12, 30), signID: morning.id))
        context.insert(SignCheck(day: day(2027, 1, 2), signID: morning.id))
        context.insert(SignCheck(day: day(2027, 1, 2), signID: early.id))
        try context.save()
        return Fixture(container: container, morning: morning, early: early)
    }

    @Test func 名前を直しても_IDと記録とメーターは同じ() throws {
        let fixture = try makeFixture()
        let id = fixture.morning.id
        #expect(try fixture.percentage() == 29) // 7 日のうち 2 日

        let signs = try fixture.signs()
        #expect(SignEditing.rename(fixture.morning, to: "朝に 10 分書く", among: signs))
        try fixture.context.save()

        #expect(try fixture.signs().map(\.name) == ["朝に 10 分書く", "早起き"])
        #expect(fixture.morning.id == id)
        #expect(try fixture.checks().filter { $0.signID == id }.count == 2)
        #expect(try fixture.percentage() == 29)
    }

    @Test func 断った名前では何も変わらない() throws {
        let fixture = try makeFixture()
        let signs = try fixture.signs()
        #expect(!SignEditing.rename(fixture.morning, to: "早起き", among: signs))
        #expect(!SignEditing.rename(fixture.morning, to: " ", among: signs))
        #expect(fixture.morning.name == "朝活")
    }

    @Test func 記録のあるサインだけ_消す前に確かめる() throws {
        let fixture = try makeFixture()
        let unused = Sign(name: "散歩", sortOrder: 2)
        fixture.context.insert(unused)
        let checks = try fixture.checks()
        #expect(SignEditing.needsDeleteConfirmation(signID: fixture.morning.id, checks: checks))
        #expect(!SignEditing.needsDeleteConfirmation(signID: unused.id, checks: checks))
    }

    @Test func 消すとそのサインの記録だけが消える() throws {
        let fixture = try makeFixture()
        SignEditing.delete(fixture.morning, checks: try fixture.checks(), in: fixture.context)
        try fixture.context.save()

        #expect(try fixture.signs().map(\.name) == ["早起き"])
        #expect(try fixture.checks().map(\.signID) == [fixture.early.id])
        #expect(try fixture.percentage() == 14) // 1/2 だけが残る
    }
}
