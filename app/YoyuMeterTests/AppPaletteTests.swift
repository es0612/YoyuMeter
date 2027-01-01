import Foundation
import Testing
@testable import YoyuMeter

/// 文字と地の色の組が、明るい表示でも暗い表示でも読めるか（WCAG の比。小さい文字は 4.5 以上、線は 3 以上）
struct AppPaletteTests {
    struct Pair: Sendable, CustomTestStringConvertible {
        let name: String
        let front: Tone
        let back: Tone
        var minimum = 4.5
        var testDescription: String { name }
    }

    static let pairs = [
        Pair(name: "文字/地", front: AppPalette.ink, back: AppPalette.page),
        Pair(name: "文字/札", front: AppPalette.ink, back: AppPalette.card),
        Pair(name: "文字/できた札", front: AppPalette.ink, back: AppPalette.coralWash),
        Pair(name: "補助/地", front: AppPalette.inkSoft, back: AppPalette.page),
        Pair(name: "補助/札", front: AppPalette.inkSoft, back: AppPalette.card),
        Pair(name: "押せる文字/地", front: AppPalette.accentText, back: AppPalette.page),
        Pair(name: "押せる文字/札", front: AppPalette.accentText, back: AppPalette.card),
        Pair(name: "押せる文字/できた札", front: AppPalette.accentText, back: AppPalette.coralWash),
        Pair(name: "珊瑚の上の文字", front: AppPalette.onCoral, back: AppPalette.coral),
        Pair(name: "まだ押せないボタン", front: AppPalette.ink, back: AppPalette.quiet),
        Pair(name: "夜の文字/地", front: AppPalette.onNight, back: AppPalette.night),
        Pair(name: "夜の文字/札", front: AppPalette.onNight, back: AppPalette.nightCard),
        Pair(name: "夜の補助/地", front: AppPalette.onNightSoft, back: AppPalette.night),
        Pair(name: "夜の補助/札", front: AppPalette.onNightSoft, back: AppPalette.nightCard),
        Pair(name: "夜の珊瑚/札", front: AppPalette.coral, back: AppPalette.nightCard),
        Pair(name: "丸の線/札", front: AppPalette.outline, back: AppPalette.card, minimum: 3),
        Pair(name: "丸の線/夜の札", front: AppPalette.outline, back: AppPalette.nightCard, minimum: 3),
    ]

    @Test(arguments: pairs) func 文字は地の上で読める(pair: Pair) {
        #expect(Self.contrast(pair.front.light, pair.back.light) >= pair.minimum)
        #expect(Self.contrast(pair.front.dark, pair.back.dark) >= pair.minimum)
    }

    @Test func 白と黒の比は21() {
        #expect(abs(Self.contrast(0xFFFFFF, 0x000000) - 21) < 0.01)
    }

    private static func contrast(_ a: UInt32, _ b: UInt32) -> Double {
        let (x, y) = (luminance(a), luminance(b))
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }

    private static func luminance(_ hex: UInt32) -> Double {
        func linear(_ shift: UInt32) -> Double {
            let value = Double((hex >> shift) & 0xFF) / 255
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(16) + 0.7152 * linear(8) + 0.0722 * linear(0)
    }
}
