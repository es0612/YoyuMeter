import SwiftUI
import SwiftData

/// 入口。初回はサインを決める案内、そのあとは 3 画面をタブで行き来する（#9）。
struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Query private var signs: [Sign]
    @Query private var checks: [SignCheck]

    @State private var selectedTab = AppTab.initial
    /// 今日の日付はここで読み、3 画面には引数で渡す
    @State private var today = Date.now

    private let calendar = Calendar.current

    var body: some View {
        Group {
            if FirstRun.needsSetup(signCount: signs.count) {
                SignSetupView()
            } else {
                tabs
            }
        }
        .onChange(of: scenePhase) { _, phase in
            // 閉じずに置いたまま次の朝に開いたとき、前の日に付けてしまわないように読み直す
            if phase == .active { today = .now }
        }
    }

    private var tabs: some View {
        TabView(selection: $selectedTab) {
            SignsView(today: today) { selectedTab = $0 }
                .tabItem { label(.signs) }
                .tag(AppTab.signs)

            NavigationStack {
                List {
                    QuitWeekSection(
                        checks: checks,
                        trackingSince: signs.map(\.createdAt).min(),
                        today: today,
                        calendar: calendar
                    )
                }
                .navigationTitle(AppTab.quit.title)
            }
            .tabItem { label(.quit) }
            .tag(AppTab.quit)

            NavigationStack {
                MyRulesView(checks: checks, today: today, calendar: calendar)
            }
            .tabItem { label(.rules) }
            .tag(AppTab.rules)
        }
    }

    private func label(_ tab: AppTab) -> some View {
        Label(tab.title, systemImage: tab.systemImage)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Sign.self, SignCheck.self, BusyItem.self, QuitRecord.self, MyRule.self], inMemory: true)
}
