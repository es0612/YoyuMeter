import SwiftUI

/// 画面の色 1 つ分。明るい表示と暗い表示の値を組で持つ（見やすさの比をテストで確かめられるように数で持つ）
struct Tone: Equatable, Sendable {
    let light: UInt32
    let dark: UInt32

    init(light: UInt32, dark: UInt32) {
        self.light = light
        self.dark = dark
    }

    /// 明るい表示でも暗い表示でも同じ色
    init(_ both: UInt32) {
        self.init(light: both, dark: both)
    }

    var color: Color {
        let (light, dark) = (light, dark)
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

/// アプリの色はここだけで決める。元はアイコン（生成りの地・珊瑚色の目盛り・黒い針）。
/// 画面には `Color.blue` や `.secondary` を直接書かない
enum AppPalette {
    /// 画面の地
    static let page = Tone(light: 0xF4F0E8, dark: 0x1B1917)
    /// 地の上に置く札
    static let card = Tone(light: 0xFFFFFF, dark: 0x2C2926)
    /// 文字と針
    static let ink = Tone(light: 0x24211E, dark: 0xF5F1EA)
    /// 補助の文字
    static let inkSoft = Tone(light: 0x655F57, dark: 0xB9B1A6)
    /// 押せる文字と、選んでいるタブ
    static let accentText = Tone(light: 0xB93A1E, dark: 0xFF9B84)
    /// 主役の珊瑚色。できた日・余裕ありの目盛り・いちばん大事なボタン
    static let coral = Tone(0xFF7558)
    /// 珊瑚色の上の文字
    static let onCoral = Tone(0x24211E)
    /// ふつうの目盛り
    static let coralPale = Tone(light: 0xFFB9A8, dark: 0x9A5545)
    /// できた札の地
    static let coralWash = Tone(light: 0xFFE2DA, dark: 0x4A2E27)
    /// 低いの目盛り・できていない日
    static let quiet = Tone(light: 0xD6D1C6, dark: 0x4B4640)
    /// まだ付けていない丸の線
    static let outline = Tone(light: 0x8F877B, dark: 0x8F877B)

    /// 「やめる」の画面の地。いつも暗い
    static let night = Tone(0x24211E)
    static let nightCard = Tone(0x383430)
    static let onNight = Tone(0xFFFFFF)
    static let onNightSoft = Tone(0xD8D2C8)
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
