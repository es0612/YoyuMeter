import Foundation

/// 今日の余裕の段。マイルールをどのきびしさで出すかを決める。
enum YoyuLevel: CaseIterable, Identifiable, Sendable {
    /// 余裕あり
    case ample
    /// ふつう
    case normal
    /// 低い
    case low

    /// メーターがこの値（%）以上なら「余裕あり」。7 日のうち 5 日（71%）からになる
    static let ampleMinimum = 70
    /// メーターがこの値（%）以上なら「ふつう」、未満なら「低い」。7 日のうち 4 日（57%）からになる（試作で色が変わる値と同じ）
    static let normalMinimum = 45

    var id: Self { self }

    /// メーターの値（%）から今日の段を決める
    static func level(forPercentage percentage: Int) -> YoyuLevel {
        if percentage >= ampleMinimum { return .ample }
        if percentage >= normalMinimum { return .normal }
        return .low
    }

    var label: String {
        switch self {
        case .ample: "余裕あり"
        case .normal: "ふつう"
        case .low: "低い"
        }
    }

    /// 画面の上に出す一言（例「7 日で 43%。今日は「低い」」）
    static func todayMessage(percentage: Int) -> String {
        "7 日で \(percentage)%。今日は「\(level(forPercentage: percentage).label)」"
    }
}
