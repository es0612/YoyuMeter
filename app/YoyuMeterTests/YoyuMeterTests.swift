import Foundation
import Testing
@testable import YoyuMeter

struct YoyuMeterTests {

    @Test func itemKeepsTimestamp() {
        let date = Date(timeIntervalSince1970: 0)
        let item = Item(timestamp: date)
        #expect(item.timestamp == date)
    }

}
