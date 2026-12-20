import Foundation
import SwiftData

/// 余裕があるときだけ自然にできている行動（例「朝活」）。1〜3 個まで決める。
@Model
final class Sign {
    /// できた日の記録（`SignCheck.signID`）から指すための ID
    var id: UUID
    var name: String
    /// 並び順（小さいほど上）
    var sortOrder: Int
    var createdAt: Date

    init(id: UUID = UUID(), name: String, sortOrder: Int, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.sortOrder = sortOrder
        self.createdAt = createdAt
    }
}

/// その日にサインができた、という 1 タップの記録。付けたら作り、外したら消す。
@Model
final class SignCheck {
    /// その日の 0 時（`Calendar.startOfDay(for:)`）
    var day: Date
    var signID: UUID

    init(day: Date, signID: UUID) {
        self.day = day
        self.signID = signID
    }
}

extension SignCheck: SignCheckRecord {}
