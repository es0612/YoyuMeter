import SwiftData
import SwiftUI

/// サインの編集（#15）: 名前を直す・並べ替える・消す・足す。朝の 1 タップと取り違えないよう、別の画面に分ける。
struct SignEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Sign.sortOrder) private var signs: [Sign]
    @Query private var checks: [SignCheck]

    @State private var newSignName = ""
    /// 名前を直しているサイン
    @State private var renamingSign: Sign? = nil
    /// 消してよいか確かめているサイン
    @State private var pendingDeletion: PendingSignDeletion? = nil
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(signs) { sign in
                        Button {
                            renamingSign = sign
                        } label: {
                            HStack(spacing: AppMetrics.gap) {
                                Text(sign.name)
                                    .foregroundStyle(AppPalette.ink.color)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                // 文字を大きくしているときは、名前の幅を先に取る
                                if !typeSize.isAccessibilitySize {
                                    Image(systemName: "pencil")
                                        .foregroundStyle(AppPalette.accentText.color)
                                        .accessibilityHidden(true)
                                }
                            }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        // 編集中の List の行でも押せるように、ボタン自身にタップを受けさせる
                        .buttonStyle(.borderless)
                        // 並べ替え中の行では、読み上げに「ボタン」と伝わらないことがあるので、はっきり付ける
                        .accessibilityAddTraits(.isButton)
                        .accessibilityHint("押すと名前を直せます")
                    }
                    .onDelete(perform: requestDelete)
                    .onMove(perform: move)
                } footer: {
                    if !signs.isEmpty {
                        Text("名前を押すと直せます。過去の記録はそのまま残ります")
                            .foregroundStyle(AppPalette.inkSoft.color)
                    }
                }
                .listRowBackground(AppPalette.card.color)

                Section("サインを足す") {
                    if SignRoster.canAdd(currentCount: signs.count) {
                        TextField("例: 朝活", text: $newSignName)
                            .frame(minHeight: 44)
                        Button("足す", action: addSign)
                            .buttonStyle(.borderless)
                            .disabled(SignRoster.cleanedName(newSignName) == nil)
                    } else {
                        Text("サインは \(SignRoster.maxSigns) 個まで")
                            .foregroundStyle(AppPalette.inkSoft.color)
                    }
                }
                .listRowBackground(AppPalette.card.color)
            }
            .appListBackground()
            .environment(\.editMode, .constant(.active))
            .navigationTitle("サインの編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") { dismiss() }
                }
            }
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
        .tint(AppPalette.accentText.color)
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
                        .listRowBackground(AppPalette.card.color)
                } footer: {
                    VStack(alignment: .leading, spacing: 4) {
                        if let message = check.message {
                            Text(message)
                                .foregroundStyle(AppPalette.accentText.color)
                        }
                        Text("これまでの記録とメーターは、そのまま引き継ぎます")
                    }
                }
            }
            .appListBackground()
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
    SignEditorView()
        .modelContainer(for: [Sign.self, SignCheck.self], inMemory: true)
}
#endif
