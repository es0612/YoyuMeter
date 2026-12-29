import SwiftData
import SwiftUI

/// 今週やめる 1 つ（#3）: メーターが下がったら案内し、選んだものを週の終わりまで出す。翌週は、先週やめたものとメーターの前後を並べる。
struct QuitWeekSection: View {
    let checks: [SignCheck]
    /// いちばん古いサインを作った日時（使い始めの数日に案内を出さないため）。サインが無ければ nil
    let trackingSince: Date?
    let today: Date
    let calendar: Calendar

    @Query private var quits: [QuitRecord]

    var body: some View {
        let current = QuitWeekCalculator.currentQuit(in: quits, today: today, calendar: calendar)
        let review = QuitWeekCalculator.lastWeekReview(quits: quits, checks: checks, today: today, calendar: calendar)
        let missed = QuitWeekCalculator.missedDays(checks: checks, today: today, calendar: calendar)

        Section("今週やめる 1 つ") {
            if let review {
                VStack(alignment: .leading, spacing: 4) {
                    Text("先週やめた: \(review.itemName)")
                        .font(.headline)
                    Text("メーター \(review.meterBefore)% → \(review.meterAfter)%")
                        .font(.title3.bold())
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("先週やめた \(review.itemName)。メーターは \(review.meterBefore) パーセントから \(review.meterAfter) パーセント")
            }

            if let current {
                Text(QuitWeekCalculator.currentQuitMessage(itemName: current.itemName))
                    .font(.headline)
                NavigationLink("選び直す") {
                    BusyItemsView(today: today, calendar: calendar)
                }
            } else if QuitWeekCalculator.shouldSuggest(checks: checks, trackingSince: trackingSince, today: today, calendar: calendar) {
                Text("直近 \(QuitWeekCalculator.lookbackDays) 日のうち \(missed) 日、サインができていません。いま忙しくしているものから、今週やめるものを 1 つ選びませんか")
                NavigationLink("やめる 1 つを選ぶ") {
                    BusyItemsView(today: today, calendar: calendar)
                }
            } else {
                NavigationLink("忙しくしているものを並べておく") {
                    BusyItemsView(today: today, calendar: calendar)
                }
            }
        }
    }
}

/// いま自分を忙しくしているものの一覧。足す・消す・今週やめる 1 つを選ぶ。
struct BusyItemsView: View {
    let today: Date
    let calendar: Calendar

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \BusyItem.sortOrder) private var items: [BusyItem]

    @State private var newName = ""
    @State private var newFrequency = ""
    @State private var saveFailed = false

    var body: some View {
        List {
            Section {
                if items.isEmpty {
                    Text("いま自分を忙しくしているものを、下で足してください")
                        .foregroundStyle(.secondary)
                }
                ForEach(items) { item in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                            if !item.frequencyNote.isEmpty {
                                Text(item.frequencyNote)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        Button("今週やめる") {
                            choose(item)
                        }
                        .buttonStyle(.bordered)
                        .frame(minHeight: 44)
                    }
                }
                .onDelete(perform: delete)
            } header: {
                Text("いま忙しくしているもの")
            }

            Section("足す") {
                TextField("例: 夜のメール返信", text: $newName)
                TextField("頻度のメモ（例: ほぼ毎日）", text: $newFrequency)
                Button("足す", action: add)
                    .disabled(SignRoster.cleanedName(newName) == nil)
            }
        }
        .navigationTitle("やめる 1 つ")
        .saveFailureAlert(isPresented: $saveFailed)
    }

    private func choose(_ item: BusyItem) {
        let saved = Persist.perform(in: modelContext) {
            try QuitChooser.choose(item, today: today, calendar: calendar, context: modelContext)
        }
        if saved {
            dismiss()
        } else {
            saveFailed = true
        }
    }

    private func add() {
        guard let name = SignRoster.cleanedName(newName) else { return }
        let nextOrder = (items.map(\.sortOrder).max() ?? -1) + 1
        let note = newFrequency.trimmingCharacters(in: .whitespacesAndNewlines)
        let saved = Persist.perform(in: modelContext) {
            modelContext.insert(BusyItem(name: name, frequencyNote: note, sortOrder: nextOrder))
        }
        guard saved else {
            // 書いた文字は残す
            saveFailed = true
            return
        }
        newName = ""
        newFrequency = ""
    }

    private func delete(at offsets: IndexSet) {
        let saved = Persist.perform(in: modelContext) {
            for index in offsets {
                // 過去の「やめる」の記録は名前を持っているので、消しても残る
                modelContext.delete(items[index])
            }
        }
        if !saved { saveFailed = true }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        BusyItemsView(today: .now, calendar: .current)
    }
    .modelContainer(for: [BusyItem.self, QuitRecord.self], inMemory: true)
}
#endif
