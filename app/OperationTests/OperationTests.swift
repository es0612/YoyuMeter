import XCTest

/// 主な操作を、本物の画面で人と同じ順に押して確かめる（automation-loop #39）。
/// ユニットテストでは見えない「押しても動かない」を、マージの前に見つけるためのもの。
/// 増やすほど遅く不安定になるので、3 本くらいまでに絞る。見本は `app/StoreShots/App/ShotsApp.swift` が入れる。
final class OperationTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
    }

    override func tearDown() async throws {
        await shootFailure()
    }

    /// 編集 → 名前を押す → 直す → 保存 → けさの画面の名前が変わる。
    /// PR #27 では、ユニットテストは全部通ったのに、名前を押しても直す画面が開かなかった。
    @MainActor
    func testRenameSign() throws {
        launch()
        let oldName = "子どもより先に起きる", newName = oldName + "2"

        try tapButton("編集")
        try require(app.buttons["完了"], "編集が始まらない")
        try tapEditingRow(oldName)
        let editor = app.navigationBars["サインの名前を直す"]
        try require(editor, "名前を押しても、直す画面が開かない")
        shoot("1-rename")

        // シートの下の画面にも「サインを足す」の欄があるので、いまの名前が入っている欄を選ぶ
        let field = app.textFields.matching(NSPredicate(format: "value == %@", oldName)).firstMatch
        try require(field, "名前の欄が無い")
        // 字の終わりより右を押して、うしろに足す
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        field.typeText("2")
        try tapButton("保存")
        XCTAssertTrue(editor.waitForNonExistence(timeout: 10), "保存しても、直す画面が閉じない")
        try tapButton("完了")
        try require(button(newName), "けさの画面の名前が変わっていない")
        XCTAssertFalse(button(oldName).exists, "前の名前が残っている")
        shoot("2-saved")
    }

    @MainActor
    private func launch() {
        XCUIDevice.shared.orientation = .portrait
        app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"]
        app.launch()
    }

    @MainActor
    private func button(_ label: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label == %@", label)).firstMatch
    }

    /// シートの下の画面にも同じ名前のボタンが残るので、実際に押せるものを選ぶ
    @MainActor
    private func tapButton(_ label: String) throws {
        let found = app.buttons.matching(NSPredicate(format: "label == %@", label))
        let deadline = Date().addingTimeInterval(15)
        while Date() < deadline {
            if let target = found.allElementsBoundByIndex.first(where: \.isHittable) {
                target.tap()
                return
            }
            Thread.sleep(forTimeInterval: 0.5)
        }
        try stop("押せるボタンが無い: \(label)")
    }

    /// 編集中の一覧で、名前の書いてある所を押す。
    /// 編集中の行の名前はボタンとして見つからないので、同じ行の「削除」の高さで、画面のまん中あたりを押す
    @MainActor
    private func tapEditingRow(_ name: String) throws {
        let delete = button("削除、\(name)")
        try require(delete, "編集中の行が無い: \(name)")
        print("DUMP-BEGIN\n\(app.debugDescription)\nDUMP-END")
        Thread.sleep(forTimeInterval: 1) // 一覧が編集の形に変わり終わるのを待つ
        app.windows.firstMatch.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: app.windows.firstMatch.frame.width * 0.45, dy: delete.frame.midY)).tap()
    }

    /// 出てくるまで待つ。出なければ止める
    @MainActor
    private func require(_ element: XCUIElement, _ message: String) throws {
        if !element.waitForExistence(timeout: 15) { try stop(message) }
    }

    /// そのとき画面にある部品の名前を残して止める
    @MainActor
    private func stop(_ message: String) throws -> Never {
        let labels = (app.buttons.allElementsBoundByIndex + app.staticTexts.allElementsBoundByIndex).map(\.label)
        XCTFail("\(message) / 画面: \(labels)")
        throw Stopped()
    }

    private struct Stopped: Error {}

    /// 落ちたときの画面を残す
    @MainActor
    private func shootFailure() {
        if let run = testRun, !run.hasSucceeded { shoot("failure") }
    }

    @MainActor
    private func shoot(_ name: String) {
        Thread.sleep(forTimeInterval: 1) // 画面の切り替わりが終わるのを待つ
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
