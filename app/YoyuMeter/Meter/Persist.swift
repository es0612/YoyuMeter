import SwiftData
import SwiftUI

/// 書き込みを、その場で端末に保存する（#29）。
/// SwiftData の自動保存は少し遅れて走るので、任せたままだと、書いた直後にアプリが終わったときに消える。
@MainActor
enum Persist {
    static let failureTitle = "保存できませんでした"
    static let failureMessage = "端末の空き容量を確かめて、もう一度試してください"

    /// `change` を行って保存する。失敗したら変更を取り消して false を返す（画面と保存した中身を食い違わせないため）。
    /// `save` は、失敗したときの動きをテストで確かめるために外から渡せるようにしてある
    static func perform(
        in context: ModelContext,
        save: (ModelContext) throws -> Void = { try $0.save() },
        _ change: () throws -> Void
    ) -> Bool {
        do {
            try change()
            try save(context)
            return true
        } catch {
            context.rollback()
            return false
        }
    }
}

extension View {
    /// 保存に失敗したことを知らせる
    func saveFailureAlert(isPresented: Binding<Bool>) -> some View {
        alert(Persist.failureTitle, isPresented: isPresented) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(Persist.failureMessage)
        }
    }
}
