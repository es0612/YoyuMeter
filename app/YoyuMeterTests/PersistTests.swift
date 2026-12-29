import Foundation
import SwiftData
import Testing
@testable import YoyuMeter

/// 書いた直後に終了しても残ること（#29）。別の `ModelContext` には、保存済みのものだけが見える
@MainActor
struct PersistTests {
    private struct SaveFailed: Error {}

    private func makeContainer() throws -> ModelContainer {
        try ModelContainer(
            for: Sign.self, SignCheck.self, BusyItem.self, QuitRecord.self, MyRule.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    @Test func 足したものは_すぐ別の読み手から見える() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let sign = Sign(name: "朝活", sortOrder: 0)

        #expect(Persist.perform(in: context) {
            context.insert(sign)
            context.insert(SignCheck(day: Date(timeIntervalSince1970: 0), signID: sign.id))
            context.insert(MyRule(name: "夜の作業", sortOrder: 0))
        })

        let reader = ModelContext(container)
        #expect(try reader.fetch(FetchDescriptor<Sign>()).map(\.name) == ["朝活"])
        #expect(try reader.fetch(FetchDescriptor<SignCheck>()).map(\.signID) == [sign.id])
        #expect(try reader.fetch(FetchDescriptor<MyRule>()).map(\.name) == ["夜の作業"])
    }

    @Test func 直した名前と消したことも_すぐ別の読み手から見える() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let morning = Sign(name: "朝活", sortOrder: 0)
        let walk = Sign(name: "散歩", sortOrder: 1)
        context.insert(morning)
        context.insert(walk)
        try context.save()

        #expect(Persist.perform(in: context) {
            SignEditing.rename(morning, to: "朝に書く", among: [morning, walk])
            SignEditing.delete(walk, checks: [], in: context)
        })

        #expect(try ModelContext(container).fetch(FetchDescriptor<Sign>()).map(\.name) == ["朝に書く"])
    }

    @Test func 今週やめる1つも_すぐ別の読み手から見える() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let item = BusyItem(name: "夜のメール返信", frequencyNote: "", sortOrder: 0)

        #expect(Persist.perform(in: context) {
            context.insert(item)
            try QuitChooser.choose(item, today: Date(timeIntervalSince1970: 0), calendar: .current, context: context)
        })

        #expect(try ModelContext(container).fetch(FetchDescriptor<QuitRecord>()).map(\.itemName) == ["夜のメール返信"])
    }

    @Test func 保存に失敗したら_足したものを取り消して知らせる() throws {
        let container = try makeContainer()
        let context = container.mainContext

        #expect(!Persist.perform(in: context, save: { _ in throw SaveFailed() }) {
            context.insert(Sign(name: "朝活", sortOrder: 0))
        })
        #expect(try context.fetch(FetchDescriptor<Sign>()).isEmpty)

        // 失敗したものが残って、次の正しい保存を邪魔しない
        #expect(Persist.perform(in: context) { context.insert(Sign(name: "散歩", sortOrder: 0)) })
        #expect(try ModelContext(container).fetch(FetchDescriptor<Sign>()).map(\.name) == ["散歩"])
    }
}
