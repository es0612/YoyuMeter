import SwiftData
import SwiftUI

/// ストア用の画像を撮るときだけ使う入口（`app/screenshots.yml`）。配信するアプリには入らない。
/// 画面は本物の `ContentView` で、見本をメモリの中だけに入れる。
@main
struct ShotsApp: App {
    private let container: ModelContainer
    private let keyboard = KeyboardCloser()

    init() {
        do {
            container = try ModelContainer(
                for: Sign.self, SignCheck.self, BusyItem.self, QuitRecord.self, MyRule.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
            if !ProcessInfo.processInfo.arguments.contains("-NoSample") {
                try ShotsSample.insert(into: container.mainContext, now: .now)
            }
        } catch {
            fatalError("見本を入れられない: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}

/// 打ち終わって 3 秒たったらキーボードを閉じる（画面の下半分が隠れたまま写らないように）
@MainActor
private final class KeyboardCloser {
    private var pending: Task<Void, Never>?

    init() {
        for name in [UITextField.textDidChangeNotification, UITextView.textDidChangeNotification] {
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.schedule() }
            }
        }
    }

    private func schedule() {
        pending?.cancel()
        pending = Task {
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

/// 見本（中身は架空）
@MainActor
private enum ShotsSample {
    static func insert(into context: ModelContext, now: Date) throws {
        let calendar = Calendar.current
        func day(_ daysAgo: Int) -> Date {
            calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: now)) ?? now
        }
        let signs = ["朝活（話す・書く）", "子どもより先に起きる", "昼に 10 分散歩"].enumerated().map {
            Sign(name: $0.element, sortOrder: $0.offset, createdAt: day(30))
        }
        signs.forEach { context.insert($0) }
        // 7 日のうち 3 日だけできていて、メーターは 43%（低い）
        for (daysAgo, index) in [(6, 0), (6, 1), (5, 1), (1, 2)] {
            context.insert(SignCheck(day: day(daysAgo), signID: signs[index].id))
        }
        for (order, item) in [("夜のメール返信", "ほぼ毎日"), ("調べもの", "週 4"), ("資料の作り直し", "週 2"), ("新しい道具のおためし", "週 1")].enumerated() {
            context.insert(BusyItem(name: item.0, frequencyNote: item.1, sortOrder: order))
        }
        for (order, rule) in [
            ("夜の作業", "23 時まで", "22 時まで", "今日はしない"),
            ("新しい予定", "入れてよい", "1 つまで", "入れない"),
            ("スマホ", "寝る 30 分前まで", "寝る 1 時間前まで", "寝室に持ち込まない"),
        ].enumerated() {
            context.insert(MyRule(name: rule.0, ampleText: rule.1, normalText: rule.2, lowText: rule.3, sortOrder: order))
        }
        try context.save()
    }
}
