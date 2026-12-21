import Foundation
import SwiftData

/// 「今週は○○をやめる」を記録する。週に 1 つなので、今週すでに選んでいれば選び直しとして上書きする。
@MainActor
enum QuitChooser {
    @discardableResult
    static func choose(_ item: BusyItem, today: Date, calendar: Calendar, context: ModelContext) throws -> QuitRecord {
        let start = QuitWeekCalculator.weekStart(for: today, calendar: calendar)
        let thisWeek = try context.fetch(FetchDescriptor<QuitRecord>()).filter {
            calendar.isDate($0.weekStart, inSameDayAs: start)
        }
        if let existing = thisWeek.first {
            existing.itemName = item.name
            existing.itemID = item.id
            existing.chosenAt = today
            // 同じ週の記録が 2 つ以上あったら 1 つに揃える
            for extra in thisWeek.dropFirst() {
                context.delete(extra)
            }
            return existing
        }
        let record = QuitRecord(weekStart: start, itemName: item.name, itemID: item.id, chosenAt: today)
        context.insert(record)
        return record
    }
}
