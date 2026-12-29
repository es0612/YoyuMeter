import SwiftData
import SwiftUI

/// 今日のマイルール（#4）: メーターから今日の段を決め、その段に自分で書いたルールを出す。手で段を切り替えても見られる。
struct MyRulesView: View {
    let checks: [SignCheck]
    let today: Date
    let calendar: Calendar

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MyRule.sortOrder) private var rules: [MyRule]

    /// 手で選んだ段。選んでいなければ nil で、今日の段を出す
    @State private var selectedLevel: YoyuLevel? = nil
    @State private var isAdding = false
    @State private var editingRule: MyRule? = nil
    @State private var saveFailed = false

    var body: some View {
        let percentage = MeterCalculator.percentage(checks: checks, today: today, calendar: calendar)
        let todayLevel = YoyuLevel.level(forPercentage: percentage)
        let level = selectedLevel ?? todayLevel

        List {
            Section {
                Text(YoyuLevel.todayMessage(percentage: percentage))
                    .font(.headline)
                Picker("余裕の段", selection: Binding(get: { level }, set: { selectedLevel = $0 })) {
                    ForEach(YoyuLevel.allCases) { level in
                        Text(level.label).tag(level)
                    }
                }
                .pickerStyle(.segmented)
                if level != todayLevel {
                    Button("今日の段に戻す") {
                        selectedLevel = nil
                    }
                }
            }

            Section(level == todayLevel ? "今日のマイルール" : "「\(level.label)」のときのマイルール") {
                if rules.isEmpty {
                    Text("夜の作業・新しい予定・スマホの時間など、余裕で変えたいことを足してください")
                        .foregroundStyle(.secondary)
                }
                ForEach(rules) { rule in
                    Button {
                        editingRule = rule
                    } label: {
                        MyRuleRow(name: rule.name, text: rule.text(for: level))
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("押すと書き直せます")
                }
                .onDelete(perform: delete)
            }

            Section {
                Button("マイルールを足す") {
                    isAdding = true
                }
            }
        }
        .navigationTitle("今日のマイルール")
        .saveFailureAlert(isPresented: $saveFailed)
        .sheet(isPresented: $isAdding) {
            MyRuleEditor(rule: nil, nextOrder: (rules.map(\.sortOrder).max() ?? -1) + 1)
        }
        .sheet(item: $editingRule) { rule in
            MyRuleEditor(rule: rule, nextOrder: rule.sortOrder)
        }
    }

    private func delete(at offsets: IndexSet) {
        let saved = Persist.perform(in: modelContext) {
            for index in offsets {
                modelContext.delete(rules[index])
            }
        }
        if !saved { saveFailed = true }
    }
}

private struct MyRuleRow: View {
    let name: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(name)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if text.isEmpty {
                Text("この段のルールはまだ書いていません")
                    .foregroundStyle(.secondary)
            } else {
                Text(text)
                    .font(.title3.bold())
            }
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// マイルール 1 項目を足す・書き直す
private struct MyRuleEditor: View {
    /// 書き直すルール。足すときは nil
    let rule: MyRule?
    let nextOrder: Int

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var ampleText: String
    @State private var normalText: String
    @State private var lowText: String
    @State private var saveFailed = false

    init(rule: MyRule?, nextOrder: Int) {
        self.rule = rule
        self.nextOrder = nextOrder
        _name = State(initialValue: rule?.name ?? "")
        _ampleText = State(initialValue: rule?.ampleText ?? "")
        _normalText = State(initialValue: rule?.normalText ?? "")
        _lowText = State(initialValue: rule?.lowText ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("何のルール？") {
                    TextField("例: 夜の作業", text: $name)
                }
                Section("余裕あり のとき") {
                    TextField("例: 23 時まで", text: $ampleText, axis: .vertical)
                }
                Section("ふつう のとき") {
                    TextField("例: 22 時まで", text: $normalText, axis: .vertical)
                }
                Section("低い のとき") {
                    TextField("例: 今日はしない", text: $lowText, axis: .vertical)
                }
            }
            .saveFailureAlert(isPresented: $saveFailed)
            .navigationTitle(rule == nil ? "マイルールを足す" : "マイルールを直す")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("やめる") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存", action: save)
                        .disabled(SignRoster.cleanedName(name) == nil)
                }
            }
        }
    }

    private func save() {
        guard let cleanedName = SignRoster.cleanedName(name) else { return }
        let saved = Persist.perform(in: modelContext) {
            let target = rule ?? MyRule(name: cleanedName, sortOrder: nextOrder)
            target.name = cleanedName
            target.ampleText = SignRoster.cleanedName(ampleText) ?? ""
            target.normalText = SignRoster.cleanedName(normalText) ?? ""
            target.lowText = SignRoster.cleanedName(lowText) ?? ""
            if rule == nil {
                modelContext.insert(target)
            }
        }
        if saved {
            dismiss()
        } else {
            saveFailed = true
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        MyRulesView(checks: [], today: .now, calendar: .current)
    }
    .modelContainer(for: MyRule.self, inMemory: true)
}
#endif
