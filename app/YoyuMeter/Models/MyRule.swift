import Foundation
import SwiftData

/// 自分で決めたマイルール 1 項目（例「夜の作業」）。余裕の段ごとに、自分の言葉で書いておく。
@Model
final class MyRule {
    var id: UUID
    var name: String
    /// 余裕ありの日のルール（例「23 時まで」）。空でもよい
    var ampleText: String
    /// ふつうの日のルール（例「22 時まで」）。空でもよい
    var normalText: String
    /// 余裕が低い日のルール（例「今日はしない」）。空でもよい
    var lowText: String
    /// 並び順（小さいほど上）
    var sortOrder: Int
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        ampleText: String = "",
        normalText: String = "",
        lowText: String = "",
        sortOrder: Int,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.ampleText = ampleText
        self.normalText = normalText
        self.lowText = lowText
        self.sortOrder = sortOrder
        self.createdAt = createdAt
    }

    /// その段で守るルール
    func text(for level: YoyuLevel) -> String {
        switch level {
        case .ample: ampleText
        case .normal: normalText
        case .low: lowText
        }
    }
}
