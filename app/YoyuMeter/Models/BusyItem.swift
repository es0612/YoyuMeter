import Foundation
import SwiftData

/// いま自分を忙しくしているもの（例「夜のメール返信・ほぼ毎日」）。自分で並べておき、メーターが下がったらここから今週やめる 1 つを選ぶ。
@Model
final class BusyItem {
    var id: UUID
    var name: String
    /// 頻度のメモ（例「週 3」「ほぼ毎日」）。自由に書く。空でもよい
    var frequencyNote: String
    /// 並び順（小さいほど上）
    var sortOrder: Int
    var createdAt: Date

    init(id: UUID = UUID(), name: String, frequencyNote: String = "", sortOrder: Int, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.frequencyNote = frequencyNote
        self.sortOrder = sortOrder
        self.createdAt = createdAt
    }
}

/// 「今週は○○をやめる」の記録。週（月曜始まり）に 1 つ。
@Model
final class QuitRecord {
    /// その週の月曜の 0 時（`QuitWeekCalculator.weekStart(for:calendar:)`）
    var weekStart: Date
    /// 選んだときの名前（あとで BusyItem を消したり名前を変えたりしても、記録は選んだときのまま残す）
    var itemName: String
    var itemID: UUID?
    var chosenAt: Date

    init(weekStart: Date, itemName: String, itemID: UUID? = nil, chosenAt: Date) {
        self.weekStart = weekStart
        self.itemName = itemName
        self.itemID = itemID
        self.chosenAt = chosenAt
    }
}

extension QuitRecord: QuitRecording {}
