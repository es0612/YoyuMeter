import Foundation

/// 半円のメーターの目盛り。左の端が 0%、右の端が 100%
enum MeterGauge {
    /// 1 つの段の帯。`start`・`end` は 0〜1
    struct Band: Equatable, Sendable {
        let level: YoyuLevel
        let start: Double
        let end: Double

        var middle: Double { (start + end) / 2 }
    }

    /// 左から、低い・ふつう・余裕あり。境目は `YoyuLevel` の決まりと同じ値を使う
    static let bands: [Band] = {
        let normal = Double(YoyuLevel.normalMinimum) / 100
        let ample = Double(YoyuLevel.ampleMinimum) / 100
        return [
            Band(level: .low, start: 0, end: normal),
            Band(level: .normal, start: normal, end: ample),
            Band(level: .ample, start: ample, end: 1),
        ]
    }()

    /// 針の位置（0〜1）
    static func needle(percentage: Int) -> Double {
        min(max(Double(percentage) / 100, 0), 1)
    }

    /// 画面に出す 1 行（例「この 7 日で 3 日できた（43%）」）
    static func summary(doneDays: Int, percentage: Int) -> String {
        "この \(MeterCalculator.windowDays) 日で \(doneDays) 日できた（\(percentage)%）"
    }
}
