import Foundation
import SwiftData

/// サインの名前を直すときの、入力の確かめ
enum SignRenameCheck: Equatable, Sendable {
    /// この名前に直せる（前後の空白は除いてある）
    case ok(String)
    /// 空（空白だけを含む）
    case empty
    /// ほかのサインと同じ
    case duplicate

    /// 直せないときに出す理由。空のときは入力欄を見れば分かるので出さない
    var message: String? {
        self == .duplicate ? "ほかのサインと同じ名前です" : nil
    }
}

/// サインの名前を直す・消す（#15）
enum SignEditing {
    /// 記録のあるサインを消す前に出す一言
    static let deleteWarning = "過去の記録も消え、メーターが変わります"

    /// `others` は、直すサインを除いた残りのサインの名前
    static func checkName(_ name: String, others: [String]) -> SignRenameCheck {
        guard let cleaned = SignRoster.cleanedName(name) else { return .empty }
        return others.contains(cleaned) ? .duplicate : .ok(cleaned)
    }

    /// 名前だけを直す。ID を変えないので、過去の記録（`SignCheck.signID`）はそのまま引き継ぐ。
    /// 空か、`signs` のほかのサインと同じ名前なら、何も変えず false を返す
    @discardableResult
    static func rename(_ sign: Sign, to name: String, among signs: [Sign]) -> Bool {
        let others = signs.filter { $0.id != sign.id }.map(\.name)
        guard case .ok(let cleaned) = checkName(name, others: others) else { return false }
        sign.name = cleaned
        return true
    }

    /// 消す前に確かめるか（そのサインの記録が 1 つでもあるとき）
    static func needsDeleteConfirmation<Record: SignCheckRecord>(signID: UUID, checks: [Record]) -> Bool {
        checks.contains { $0.signID == signID }
    }

    /// サインと、そのサインの記録を消す（ほかのサインの記録で、その日は「できた」のまま残る）
    static func delete(_ sign: Sign, checks: [SignCheck], in context: ModelContext) {
        for check in checks where check.signID == sign.id {
            context.delete(check)
        }
        context.delete(sign)
    }
}
