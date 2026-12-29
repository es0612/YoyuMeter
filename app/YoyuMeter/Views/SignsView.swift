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
    @State private var editMode: EditMode = .inactive
    /// 名前を直しているサイン
    @State private var renamingSign: Sign? = nil
    /// 消してよいか確かめているサイン
    @State private var pendingDeletion: PendingSignDeletion? = nil
    @State private var saveFailed = false

    private let calendar = Calendar.current

    var body: some View {
        let days = MeterCalculator.days(checks: checks, today: today, calendar: calendar)
        let percentage = MeterCalculator.percentage(checks: checks, today: today, calendar: calendar)

        NavigationStack {
            List {
                Section {
                    meter(percentage: percentage, days: days)
                }

                Section {
                    if signs.isEmpty {
                        Text("余裕があるときだけ自然にできている行動を、下で 1〜3 個決めてください")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(signs) { sign in
                        if editMode.isEditing {
                            // 編集の間だけ、押すと名前を直せる（朝の 1 タップと取り違えないように分ける。#15）
                            Button {
                                renamingSign = sign
                            } label: {
                                Label(sign.name, systemImage: "pencil")
                                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                    .contentShape(Rectangle())
                            }
                            // 編集中の List の行でも押せるように、ボタン自身にタップを受けさせる
                            .buttonStyle(.borderless)
                            .accessibilityHint("押すと名前を直せます")
                        } else {
                            let checked = MeterCalculator.isChecked(signID: sign.id, on: today, in: checks, calendar: calendar)
                            Button {
                                toggle(sign, on: today)
                            } label: {
                                Label(sign.name, systemImage: checked ? "checkmark.circle.fill" : "circle")
                                    .frame(minHeight: 44)
                            }
                            .accessibilityValue(checked ? "できた" : "まだ")
                        }
                    }
                    .onDelete(perform: requestDelete)
                    .onMove(perform: move)
                } header: {
                    Text("けさのサイン")
                } footer: {
                    if editMode.isEditing && !signs.isEmpty {
                        Text("名前を押すと直せます。過去の記録はそのまま残ります")
                    }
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
                // EditButton は使わず、行の表示と同じ `editMode` を直接切り替える
                Button(editMode.isEditing ? "完了" : "編集") {
                    withAnimation { editMode = editMode.isEditing ? .inactive : .active }
                }
            }
            // NavigationStack の外に付けると中の List に届かず、行が編集中に変わらない（#15）
            .environment(\.editMode, $editMode)
            .sheet(item: $renamingSign) { sign in
                SignRenameEditor(sign: sign, signs: signs)
            }
            .alert(
                "「\(pendingDeletion?.name ?? "")」を消しますか？",
                isPresented: Binding(get: { pendingDeletion != nil }, set: { if !$0 { pendingDeletion = nil } }),
                presenting: pendingDeletion
            ) { pending in
                Button("消す", role: .destructive) { confirmDelete(pending) }
                Button("やめる", role: .cancel) {}
            } message: { _ in
                Text(SignEditing.deleteWarning)
            }
            .saveFailureAlert(isPresented: $saveFailed)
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
        write {
            if matching.isEmpty {
                modelContext.insert(SignCheck(day: calendar.startOfDay(for: today), signID: sign.id))
            } else {
                for check in matching {
                    modelContext.delete(check)
                }
            }
        }
    }

    /// 変更してすぐ保存する。失敗したら知らせる（#29）
    @discardableResult
    private func write(_ change: () -> Void) -> Bool {
        let saved = Persist.perform(in: modelContext, change)
        if !saved { saveFailed = true }
        return saved
    }

    private func addSign() {
        guard SignRoster.canAdd(currentCount: signs.count),
              let name = SignRoster.cleanedName(newSignName) else { return }
        let nextOrder = (signs.map(\.sortOrder).max() ?? -1) + 1
        // 失敗したときは、書いた名前を残す
        if write({ modelContext.insert(Sign(name: name, sortOrder: nextOrder)) }) {
            newSignName = ""
        }
    }

    /// 記録のあるサインは確かめてから消す。記録が無ければメーターは変わらないので、そのまま消す
    private func requestDelete(at offsets: IndexSet) {
        for sign in offsets.map({ signs[$0] }) {
            if SignEditing.needsDeleteConfirmation(signID: sign.id, checks: checks) {
                pendingDeletion = PendingSignDeletion(id: sign.id, name: sign.name)
            } else {
                write { SignEditing.delete(sign, checks: checks, in: modelContext) }
            }
        }
    }

    private func confirmDelete(_ pending: PendingSignDeletion) {
        guard let sign = signs.first(where: { $0.id == pending.id }) else { return }
        write { SignEditing.delete(sign, checks: checks, in: modelContext) }
    }

    private func move(from source: IndexSet, to destination: Int) {
        write {
            for (order, sign) in SignRoster.moved(signs, from: source, to: destination).enumerated() {
                sign.sortOrder = order
            }
        }
    }
}

/// 消してよいか確かめている 1 つ。消したあとにモデルを読まないよう、ID と名前だけを写しておく
private struct PendingSignDeletion: Identifiable {
    let id: UUID
    let name: String
}

/// サインの名前を直す（#15）。ID は変えないので、記録とメーターはそのまま
private struct SignRenameEditor: View {
    let sign: Sign
    /// 同じ名前を断るための、いまの全部のサイン
    let signs: [Sign]

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var saveFailed = false

    init(sign: Sign, signs: [Sign]) {
        self.sign = sign
        self.signs = signs
        _name = State(initialValue: sign.name)
    }

    var body: some View {
        let check = SignEditing.checkName(name, others: signs.filter { $0.id != sign.id }.map(\.name))

        NavigationStack {
            Form {
                Section {
                    TextField("例: 朝活", text: $name)
                        .frame(minHeight: 44)
                } footer: {
                    VStack(alignment: .leading, spacing: 4) {
                        if let message = check.message {
                            Text(message)
                                .foregroundStyle(.red)
                        }
                        Text("これまでの記録とメーターは、そのまま引き継ぎます")
                    }
                }
            }
            .saveFailureAlert(isPresented: $saveFailed)
            .navigationTitle("サインの名前を直す")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("やめる") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存", action: save)
                        .disabled(!canSave(check))
                }
            }
        }
    }

    private func canSave(_ check: SignRenameCheck) -> Bool {
        if case .ok = check { return true }
        return false
    }

    private func save() {
        var renamed = false
        let saved = Persist.perform(in: modelContext) {
            renamed = SignEditing.rename(sign, to: name, among: signs)
        }
        if !saved {
            saveFailed = true
        } else if renamed {
            dismiss()
        }
    }
}

#if DEBUG
#Preview {
    SignsView(today: .now) { _ in }
        .modelContainer(for: [Sign.self, SignCheck.self, BusyItem.self, QuitRecord.self, MyRule.self], inMemory: true)
}
#endif
