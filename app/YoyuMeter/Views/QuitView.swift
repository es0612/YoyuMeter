import SwiftData
import SwiftUI

/// 今週やめる 1 つ（#3）: いま忙しくしているものから 1 つ選んで決める。決めたら週の終わりまで大きく出す。
/// 翌週は、先週やめたものとメーターの前後を並べる。ほかの画面と切り替わったと分かるよう、地はいつも暗い色にする。
struct QuitView: View {
    let checks: [SignCheck]
    /// いちばん古いサインを作った日時（使い始めの数日に案内を出さないため）。サインが無ければ nil
    let trackingSince: Date?
    let today: Date
    let calendar: Calendar

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BusyItem.sortOrder) private var items: [BusyItem]
    @Query private var quits: [QuitRecord]

    /// 丸を付けたもの。決めるまでは保存しない
    @State private var selectedID: UUID? = nil
    /// 今週の 1 つを決めたあとに、選び直しているか
    @State private var isRechoosing = false
    @State private var isEditingItems = false
    @State private var saveFailed = false
    /// 決めた回数（手ざわりを返すきっかけ）
    @State private var chosenCount = 0

    private var selected: BusyItem? {
        items.first { $0.id == selectedID }
    }

    var body: some View {
        let current = QuitWeekCalculator.currentQuit(in: quits, today: today, calendar: calendar)
        let review = QuitWeekCalculator.lastWeekReview(quits: quits, checks: checks, today: today, calendar: calendar)
        let isChoosing = current == nil || isRechoosing

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppMetrics.section) {
                    if let review { reviewCard(review) }
                    if let current, !isRechoosing {
                        currentCard(current)
                    } else {
                        chooser
                    }
                }
                .foregroundStyle(AppPalette.onNight.color)
                .contentColumn()
                .padding(.vertical, AppMetrics.section)
            }
            .background(AppPalette.night.color)
            .safeAreaInset(edge: .bottom) {
                if isChoosing && !items.isEmpty { decideButton }
            }
            .navigationTitle(AppTab.quit.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppPalette.night.color, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                if current != nil && isRechoosing {
                    Button("選び直さない") { isRechoosing = false }
                }
            }
            .sheet(isPresented: $isEditingItems) {
                BusyItemsEditor()
            }
            .saveFailureAlert(isPresented: $saveFailed)
            .sensoryFeedback(.success, trigger: chosenCount)
        }
    }

    // MARK: 選ぶ

    private var chooser: some View {
        let suggests = QuitWeekCalculator.shouldSuggest(checks: checks, trackingSince: trackingSince, today: today, calendar: calendar)
        let missed = QuitWeekCalculator.missedDays(checks: checks, today: today, calendar: calendar)

        return VStack(alignment: .leading, spacing: AppMetrics.section) {
            VStack(alignment: .leading, spacing: AppMetrics.gap) {
                Text("今週、\n1 つだけやめる")
                    .font(.largeTitle.weight(.black))
                    .accessibilityAddTraits(.isHeader)
                Text(suggests
                    ? "直近 \(QuitWeekCalculator.lookbackDays) 日のうち \(missed) 日、サインができていません。足すより先に、1 つ手放す週に。"
                    : "いま自分を忙しくしているものを並べておくと、余裕が減ったときにすぐ選べます。")
                    .font(.subheadline)
                    .foregroundStyle(AppPalette.onNightSoft.color)
            }

            VStack(spacing: AppMetrics.gap) {
                ForEach(items) { item in
                    let isOn = item.id == selectedID
                    Button {
                        selectedID = isOn ? nil : item.id
                    } label: {
                        CheckRow(
                            title: item.name,
                            note: item.frequencyNote,
                            isOn: isOn,
                            circleOnLeading: true,
                            card: AppPalette.nightCard,
                            cardOn: AppPalette.coral,
                            text: AppPalette.onNight,
                            textOn: AppPalette.onCoral,
                            circleOn: AppPalette.onCoral,
                            markOn: AppPalette.onNight
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.frequencyNote.isEmpty ? item.name : "\(item.name)、\(item.frequencyNote)")
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
                if items.isEmpty {
                    Button("忙しくしているものを足す") { isEditingItems = true }
                        .buttonStyle(PrimaryButtonStyle())
                } else {
                    Button("足す・消す") { isEditingItems = true }
                        .font(.body.weight(.bold))
                        .foregroundStyle(AppPalette.onNightSoft.color)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
            }
        }
    }

    private var decideButton: some View {
        Button {
            if let selected { choose(selected) }
        } label: {
            Text(selected.map { "「\($0.name)」を今週やめる" } ?? "やめるものを 1 つ選ぶ")
        }
        .buttonStyle(PrimaryButtonStyle(
            fill: AppPalette.onNight,
            text: AppPalette.night,
            offFill: AppPalette.nightCard,
            offText: AppPalette.onNightSoft
        ))
        .disabled(selected == nil)
        .contentColumn()
        .padding(.vertical, 12)
        .background(AppPalette.night.color)
    }

    // MARK: 決めたあと

    private func currentCard(_ current: QuitRecord) -> some View {
        VStack(alignment: .leading, spacing: AppMetrics.section) {
            VStack(alignment: .leading, spacing: AppMetrics.gap) {
                Text("今週は")
                    .font(.title3.weight(.bold))
                Text(current.itemName)
                    .font(.largeTitle.weight(.black))
                Text("をやめる")
                    .font(.title3.weight(.bold))
            }
            .foregroundStyle(AppPalette.onCoral.color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(AppPalette.coral.color, in: RoundedRectangle(cornerRadius: AppMetrics.cardRadius))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(QuitWeekCalculator.currentQuitMessage(itemName: current.itemName))

            Text("来週の月曜に、メーターがどう変わったかを見ます。")
                .font(.subheadline)
                .foregroundStyle(AppPalette.onNightSoft.color)

            Button("選び直す") {
                selectedID = current.itemID
                isRechoosing = true
            }
            .buttonStyle(PrimaryButtonStyle(fill: AppPalette.nightCard, text: AppPalette.onNight))
        }
    }

    private func reviewCard(_ review: QuitReview) -> some View {
        VStack(alignment: .leading, spacing: AppMetrics.gap) {
            Text("先週やめた: \(review.itemName)")
                .font(.headline)
            HStack(spacing: 12) {
                Text("\(review.meterBefore)%")
                    .foregroundStyle(AppPalette.onNightSoft.color)
                Image(systemName: "arrow.right")
                    .font(.headline.weight(.black))
                Text("\(review.meterAfter)%")
                    .foregroundStyle(AppPalette.coral.color)
            }
            .font(.largeTitle.weight(.black))
            .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppPalette.nightCard.color, in: RoundedRectangle(cornerRadius: AppMetrics.cardRadius))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("先週やめた \(review.itemName)。メーターは \(review.meterBefore) パーセントから \(review.meterAfter) パーセント")
    }

    private func choose(_ item: BusyItem) {
        let saved = Persist.perform(in: modelContext) {
            try QuitChooser.choose(item, today: today, calendar: calendar, context: modelContext)
        }
        if saved {
            isRechoosing = false
            selectedID = nil
            chosenCount += 1
        } else {
            saveFailed = true
        }
    }
}

/// いま自分を忙しくしているものを足す・消す
struct BusyItemsEditor: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \BusyItem.sortOrder) private var items: [BusyItem]

    @State private var newName = ""
    @State private var newFrequency = ""
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            List {
                Section("足す") {
                    TextField("例: 夜のメール返信", text: $newName)
                        .frame(minHeight: 44)
                    TextField("頻度のメモ（例: ほぼ毎日）", text: $newFrequency)
                        .frame(minHeight: 44)
                    Button("足す", action: add)
                        .buttonStyle(.borderless)
                        .disabled(SignRoster.cleanedName(newName) == nil)
                }
                .listRowBackground(AppPalette.card.color)

                if !items.isEmpty {
                    Section("いま忙しくしているもの") {
                        ForEach(items) { item in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name)
                                    .foregroundStyle(AppPalette.ink.color)
                                if !item.frequencyNote.isEmpty {
                                    Text(item.frequencyNote)
                                        .font(.footnote)
                                        .foregroundStyle(AppPalette.inkSoft.color)
                                }
                            }
                            .frame(minHeight: 44)
                        }
                        .onDelete(perform: delete)
                    }
                    .listRowBackground(AppPalette.card.color)
                }
            }
            .appListBackground()
            .environment(\.editMode, .constant(.active))
            .navigationTitle("忙しくしているもの")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") { dismiss() }
                }
            }
            .saveFailureAlert(isPresented: $saveFailed)
        }
        .tint(AppPalette.accentText.color)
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
    QuitView(checks: [], trackingSince: nil, today: .now, calendar: .current)
        .modelContainer(for: [BusyItem.self, QuitRecord.self], inMemory: true)
}
#endif
