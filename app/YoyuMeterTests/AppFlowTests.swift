import Foundation
import SwiftData
import Testing
@testable import YoyuMeter

struct AppTabTests {
    @Test func 起動したときはサインの画面を出す() {
        #expect(AppTab.initial == .signs)
    }

    @Test func タブは試作と同じ順と名前で並ぶ() {
        #expect(AppTab.allCases.map(\.title) == ["サイン", "やめる", "マイルール"])
    }
}

struct FirstRunTests {
    @Test func サインが無ければ案内から始め_1つでもあれば出さない() {
        #expect(FirstRun.needsSetup(signCount: 0))
        #expect(!FirstRun.needsSetup(signCount: 1))
        #expect(!FirstRun.needsSetup(signCount: 3))
    }
}

struct SignSetupDraftTests {
    @Test func 入力欄はサインの上限の数だけあり_空では始められない() {
        let draft = SignSetupDraft()
        #expect(draft.names == ["", "", ""])
        #expect(!draft.canStart)
        #expect(!SignSetupDraft(names: [" ", "\u{3000}\n", ""]).canStart)
    }

    @Test func 例は3つあり_押した順に空いている欄へ入る() {
        #expect(SignSetupDraft.examples.count == 3)
        var draft = SignSetupDraft(names: ["", "昼寝しない", ""])
        draft.use(SignSetupDraft.examples[1])
        draft.use(SignSetupDraft.examples[0])
        #expect(draft.names == ["子どもより先に起きる", "昼寝しない", "朝活（話す・書く）"])
        #expect(draft.canStart)
    }

    @Test func 欄が埋まっているときと_もう入っている例は足さない() {
        var full = SignSetupDraft(names: ["朝活", "散歩", "読書"])
        #expect(!full.canUse(SignSetupDraft.examples[0]))
        full.use(SignSetupDraft.examples[0])
        #expect(full.names == ["朝活", "散歩", "読書"])

        var once = SignSetupDraft()
        once.use(SignSetupDraft.examples[2])
        once.use(SignSetupDraft.examples[2])
        #expect(once.names == ["昼に 10 分散歩", "", ""])
    }

    @Test func 保存する名前は_前後の空白と空の欄と重なりを除く() {
        #expect(SignSetupDraft(names: [" 朝活 ", "", "散歩"]).cleanedNames == ["朝活", "散歩"])
        #expect(SignSetupDraft(names: ["朝活", "朝活 ", "散歩"]).cleanedNames == ["朝活", "散歩"])
    }
}

@MainActor
struct SignSetupWithSwiftDataTests {
    @Test func 決めたサインを保存すると_案内を出さなくなる() throws {
        let container = try ModelContainer(for: Sign.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let before = try context.fetchCount(FetchDescriptor<Sign>())
        #expect(FirstRun.needsSetup(signCount: before))

        let draft = SignSetupDraft(names: ["朝活", "", "散歩"])
        for (order, name) in draft.cleanedNames.enumerated() {
            context.insert(Sign(name: name, sortOrder: order))
        }
        try context.save()

        let saved = try context.fetch(FetchDescriptor<Sign>(sortBy: [SortDescriptor(\Sign.sortOrder)]))
        #expect(saved.map(\.name) == ["朝活", "散歩"])
        #expect(!FirstRun.needsSetup(signCount: saved.count))
    }
}
