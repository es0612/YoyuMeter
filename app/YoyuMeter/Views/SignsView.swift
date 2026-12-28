import SwiftData
import SwiftUI

/// けさのサイン（#2）: 今日の各サインを 1 タップで付け外しし、直近 7 日のメーターと帯を出す。
/// 計算は `MeterCalculator`（View の外の純粋な型）が行う。
struct SignsView: View {
    /// 今日の日付（呼ぶ側が読んで渡す）
    let today: Date
    /// ほかのタブへ移る
    let onSelectTab: (AppTab) -> Void

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Sign.sortOrder) private var signs: [Sign]
    @Query private var checks: [SignCheck]
    @Query private var quits: [QuitRecord]

    @State private var newSignName = ""

    private let calendar = Calendar.current

    var body: some View {
        let days = MeterCalculator.days(checks: checks, today: today, calendar: calendar)
        let percentage = MeterCalculator.percentage(checks: checks, today: today, calendar: calendar)

        NavigationStack {
            List {
                Section {
                    meter(percentage: percentage, days: days)
                }

                Section("けさのサイン") {
                    if signs.isEmpty {
                        Text("余裕があるときだけ自然にできている行動を、下で 1〜3 個決めてください")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(signs) { sign in
                        let checked = MeterCalculator.isChecked(signID: sign.id, on: today, in: checks, calendar: calendar)
                        Button {
                            toggle(sign, on: today)
                        } label: {
                            Label(sign.name, systemImage: checked ? "checkmark.circle.fill" : "circle")
                                .frame(minHeight: 44)
                        }
                        .accessibilityValue(checked ? "できた" : "まだ")
                    }
                    .onDelete(perform: delete)
                    .onMove(perform: move)
                }

                // 付け忘れたきのうの分（#22）。きのうの記録が 1 つも無いときだけ出す
                if let yesterday = YesterdayCatchUp.dayToOffer(
                    checks: checks,
                    trackingSince: signs.map(\.createdAt).min(),
                    today: today,
                    calendar: calendar
                ) {
                    Section {
                        ForEach(signs) { sign in
                            Button {
                                toggle(sign, on: yesterday)
                            } label: {
                                Label("\(sign.name) を付ける", systemImage: "circle")
                                    .frame(minHeight: 44)
                            }
                            .accessibilityLabel("きのうの \(sign.name) を付ける")
                        }
                    } header: {
                        Text("きのうの分を付ける")
                    } footer: {
                        Text("きのうアプリを開き忘れた日に。できなかった日はそのままで")
                    }
                }

                Section("今日") {
                    // メーターが下がったことに、最初の画面で気づけるようにする（選ぶのは「やめる」のタブ）
                    if QuitWeekCalculator.needsChoice(
                        quits: quits,
                        checks: checks,
                        trackingSince: signs.map(\.createdAt).min(),
                        today: today,
                        calendar: calendar
                    ) {
                        Button("サインができていない日が続いています。今週やめる 1 つを選ぶ") {
                            onSelectTab(.quit)
                        }
                        .frame(minHeight: 44)
                    }
                    Button("今日は「\(YoyuLevel.level(forPercentage: percentage).label)」。ルールを見る") {
                        onSelectTab(.rules)
                    }
                    .frame(minHeight: 44)
                }

                Section("サインを足す") {
                    TextField("例: 朝活", text: $newSignName)
                    Button("足す", action: addSign)
                        .disabled(!SignRoster.canAdd(currentCount: signs.count) || SignRoster.cleanedName(newSignName) == nil)
                    if !SignRoster.canAdd(currentCount: signs.count) {
                        Text("サインは \(SignRoster.maxSigns) 個まで")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("よゆうメーター")
            .toolbar {
                EditButton()
            }
        }
    }

    private func meter(percentage: Int, days: [MeterDay]) -> some View {
        VStack(spacing: 12) {
            Text("7 日で \(percentage)%")
                .font(.largeTitle.bold())
                .accessibilityLabel("直近 7 日の余裕 \(percentage) パーセント")
            HStack(spacing: 6) {
                ForEach(days, id: \.day) { day in
                    VStack(spacing: 4) {
                        Text(day.weekdayLabel)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        RoundedRectangle(cornerRadius: 6)
                            .fill(day.isDone ? Color.accentColor : Color.secondary.opacity(0.2))
                            .frame(height: 26)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(day.weekdayLabel)曜日 \(day.isDone ? "できた" : "できていない")")
                }
            }
            Text("左から 6 日前 → きょう。濃い日はサインが 1 つ以上できた日")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 8)
    }

    private func toggle(_ sign: Sign, on today: Date) {
        let matching = checks.filter { $0.signID == sign.id && calendar.isDate($0.day, inSameDayAs: today) }
        if matching.isEmpty {
            modelContext.insert(SignCheck(day: calendar.startOfDay(for: today), signID: sign.id))
        } else {
            for check in matching {
                modelContext.delete(check)
            }
        }
    }

    private func addSign() {
        guard SignRoster.canAdd(currentCount: signs.count),
              let name = SignRoster.cleanedName(newSignName) else { return }
        let nextOrder = (signs.map(\.sortOrder).max() ?? -1) + 1
        modelContext.insert(Sign(name: name, sortOrder: nextOrder))
        newSignName = ""
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            let sign = signs[index]
            // 消したサインの記録も消す（ほかのサインの記録で、その日は「できた」のまま残る）
            for check in checks where check.signID == sign.id {
                modelContext.delete(check)
            }
            modelContext.delete(sign)
        }
    }

    private func move(from source: IndexSet, to destination: Int) {
        for (order, sign) in SignRoster.moved(signs, from: source, to: destination).enumerated() {
            sign.sortOrder = order
        }
    }
}

#if DEBUG
#Preview {
    SignsView(today: .now) { _ in }
        .modelContainer(for: [Sign.self, SignCheck.self, BusyItem.self, QuitRecord.self, MyRule.self], inMemory: true)
}
#endif
