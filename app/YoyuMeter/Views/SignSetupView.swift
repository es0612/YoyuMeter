import SwiftData
import SwiftUI

/// 初回の案内（#9）: 余裕のサインを 1〜3 個決めてから始める。サインが 1 つ以上できると、呼ぶ側がタブの画面に切り替える。
struct SignSetupView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var draft = SignSetupDraft()
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("余裕があるときだけ、自然にできている行動は何ですか？")
                        .font(.headline)
                    Text("それを「サイン」にして、毎朝できたかを 1 タップで付けます。直近 7 日でできた割合が、余裕のメーターになります。")
                        .foregroundStyle(.secondary)
                }

                Section("サイン（1〜\(SignRoster.maxSigns) 個。自分の言葉で）") {
                    ForEach(draft.names.indices, id: \.self) { index in
                        TextField("サイン \(index + 1)", text: $draft.names[index])
                            .frame(minHeight: 44)
                    }
                }

                Section("例（押すと上に入ります。あとから直せます）") {
                    ForEach(SignSetupDraft.examples, id: \.self) { example in
                        Button {
                            draft.use(example)
                        } label: {
                            Label(example, systemImage: "plus.circle")
                                .frame(minHeight: 44)
                        }
                        .disabled(!draft.canUse(example))
                    }
                }

                Section {
                    Button(action: start) {
                        Text("このサインで始める")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .disabled(!draft.canStart)
                }
            }
            .navigationTitle("サインを決める")
            .saveFailureAlert(isPresented: $saveFailed)
        }
    }

    private func start() {
        let saved = Persist.perform(in: modelContext) {
            for (order, name) in draft.cleanedNames.enumerated() {
                modelContext.insert(Sign(name: name, sortOrder: order))
            }
        }
        if !saved { saveFailed = true }
    }
}

#if DEBUG
#Preview {
    SignSetupView()
        .modelContainer(for: Sign.self, inMemory: true)
}
#endif
