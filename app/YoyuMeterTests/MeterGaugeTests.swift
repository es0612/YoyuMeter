import Foundation
import Testing
@testable import YoyuMeter

struct MeterGaugeTests {
    @Test func 帯は低い_ふつう_余裕ありの順で_すき間なく端から端まで並ぶ() {
        #expect(MeterGauge.bands.map(\.level) == [.low, .normal, .ample])
        #expect(MeterGauge.bands.first?.start == 0)
        #expect(MeterGauge.bands.last?.end == 1)
        #expect(MeterGauge.bands[0].end == MeterGauge.bands[1].start)
        #expect(MeterGauge.bands[1].end == MeterGauge.bands[2].start)
    }

    /// 針が指す帯と、画面に書く段の名前が食い違わない（7 日のうち 0〜7 日の全部で確かめる）
    @Test(arguments: 0...7) func 針は今日の段の帯を指す(doneDays: Int) throws {
        let percentage = Int((Double(doneDays) / 7 * 100).rounded())
        let needle = MeterGauge.needle(percentage: percentage)
        let band = try #require(MeterGauge.bands.last { $0.start <= needle })
        #expect(band.level == YoyuLevel.level(forPercentage: percentage))
    }

    @Test func 針は端からはみ出さない() {
        #expect(MeterGauge.needle(percentage: -10) == 0)
        #expect(MeterGauge.needle(percentage: 120) == 1)
    }

    @Test func できた日数と割合を1行で書く() {
        #expect(MeterGauge.summary(doneDays: 3, percentage: 43) == "この 7 日で 3 日できた（43%）")
    }
}
