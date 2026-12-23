import Foundation

/// 下のタブで行き来する 3 画面
enum AppTab: Hashable, CaseIterable, Sendable {
    /// けさのサイン
    case signs
    /// 今週やめる 1 つ
    case quit
    /// 今日のマイルール
    case rules

    /// 起動したときに出す画面。毎朝の 1 タップがいちばん先に来る
    static let initial: AppTab = .signs

    var title: String {
        switch self {
        case .signs: "サイン"
        case .quit: "やめる"
        case .rules: "マイルール"
        }
    }

    var systemImage: String {
        switch self {
        case .signs: "sun.max"
        case .quit: "minus.circle"
        case .rules: "list.bullet"
        }
    }
}

/// 初回かどうか
enum FirstRun {
    /// サインが 1 つも無ければ、サインを決める案内から始める
    static func needsSetup(signCount: Int) -> Bool {
        signCount == 0
    }
}

/// 初回にサインを決めるときの、入力中の言葉。例は入力欄に入れるだけで、自分の言葉に直してから始められる。
struct SignSetupDraft: Equatable, Sendable {
    /// 例（試作 docs/prototype.html と同じ 3 つ）
    static let examples = ["朝活（話す・書く）", "子どもより先に起きる", "昼に 10 分散歩"]

    /// 入力欄の中身（上限の数だけ用意する）
    var names = Array(repeating: "", count: SignRoster.maxSigns)

    /// 保存する名前。前後の空白を除き、空の欄と同じ名前の 2 つ目は捨てる
    var cleanedNames: [String] {
        var seen: Set<String> = []
        return names.compactMap(SignRoster.cleanedName).filter { seen.insert($0).inserted }
    }

    /// 1 つ以上決めれば始められる
    var canStart: Bool { !cleanedNames.isEmpty }

    /// その例を入れられるか（空いている欄があり、まだ同じ言葉が入っていない）
    func canUse(_ example: String) -> Bool {
        !cleanedNames.contains(example) && firstEmptyIndex != nil
    }

    /// 例を、いちばん上の空いている欄に入れる
    mutating func use(_ example: String) {
        guard canUse(example), let index = firstEmptyIndex else { return }
        names[index] = example
    }

    private var firstEmptyIndex: Int? {
        names.firstIndex { SignRoster.cleanedName($0) == nil }
    }
}
