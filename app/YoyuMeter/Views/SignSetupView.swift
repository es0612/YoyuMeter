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
                    VStack(spacing: 16) {
                        MeterGaugeView(percentage: 71)
                            .frame(maxWidth: 240)
                            .accessibilityHidden(true)
                        Text("余裕があるときだけ、\n自然にできていることは？")
                            .font(.title2.weight(.black))
                            .foregroundStyle(AppPalette.ink.color)
                        Text("それを「サイン」にして、毎朝できたかを 1 タップで付けます。直近 7 日でできた割合が、余裕のメーターになります。")
                            .font(.subheadline)
                            .foregroundStyle(AppPalette.inkSoft.color)
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }

                Section("サイン（1〜\(SignRoster.maxSigns) 個。自分の言葉で）") {
                    ForEach(draft.names.indices, id: \.self) { index in
                        TextField("サイン \(index + 1)", text: $draft.names[index])
                            .frame(minHeight: 44)
                    }
                }
                .listRowBackground(AppPalette.card.color)

                Section("例（押すと上に入ります。あとから直せます）") {
                    ForEach(SignSetupDraft.examples, id: \.self) { example in
                        Button {
                            draft.use(example)
                        } label: {
                            HStack(alignment: .firstTextBaseline, spacing: 12) {
                                Image(systemName: "plus.circle")
                                    .accessibilityHidden(true)
                                Text(example)
                                    .multilineTextAlignment(.leading)
                            }
                            .frame(minHeight: 44)
                        }
                        .disabled(!draft.canUse(example))
                    }
                }
                .listRowBackground(AppPalette.card.color)

                Section {
                    Button("このサインで始める", action: start)
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(!draft.canStart)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
            }
            .appListBackground()
            .navigationTitle("サインを決める")
            .navigationBarTitleDisplayMode(.inline)
            .saveFailureAlert(isPresented: $saveFailed)
        }
        .tint(AppPalette.accentText.color)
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
