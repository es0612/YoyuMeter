import XCTest

/// 見た目を確かめるための一時的な撮影（PR に入れる前に消す）
final class DesignCheck: XCTestCase {
    private var app: XCUIApplication!
    override func setUp() { continueAfterFailure = true }

    @MainActor func testSigns() {
        launch()
        shoot("signs")
        press("label == '朝活（話す・書く）'")
        shoot("signs-checked")
        app.swipeUp()
        shoot("signs-bottom")
    }
    @MainActor func testEdit() {
        launch()
        app.buttons["編集"].firstMatch.tap()
        shoot("edit")
        // 編集中の行はボタンとして見えないことがあるので、名前の文字の所を押す。開いたかは題で確かめる
        let name = NSPredicate(format: "label == '朝活（話す・書く）'")
        let found = app.descendants(matching: .any).matching(name).allElementsBoundByIndex
        print("[EDIT]", found.map { "\($0.elementType.rawValue) hittable=\($0.isHittable) \($0.frame)" })
        found.last(where: { $0.isHittable })?.tap()
        XCTAssertTrue(app.navigationBars["サインの名前を直す"].waitForExistence(timeout: 5), "名前を直す画面が開かない")
        shoot("rename")
    }
    @MainActor func testSetup() {
        launch(["-NoSample"])
        shoot("setup")
        press("label == '朝活（話す・書く）'")
        for _ in 0..<4 { app.swipeUp() }
        shoot("setup-bottom")
        press("label == 'このサインで始める'")
        shoot("signs-first-day")
        tab("やめる"); shoot("quit-empty")
        tab("マイルール"); shoot("rules-empty")
    }
    @MainActor func testQuit() {
        launch()
        tab("やめる")
        shoot("quit")
        press("label BEGINSWITH '夜のメール返信'")
        shoot("quit-picked")
        app.buttons["「夜のメール返信」を今週やめる"].firstMatch.tap()
        shoot("quit-decided")
        app.buttons["選び直す"].firstMatch.tap()
        shoot("quit-again")
        app.buttons["足す・消す"].firstMatch.tap()
        shoot("quit-edit")
    }
    @MainActor func testRules() {
        launch()
        tab("マイルール")
        shoot("rules")
        press("label == '余裕あり'")
        shoot("rules-ample")
        press("label == 'マイルールを足す'")
        shoot("rule-new")
    }

    @MainActor private func launch(_ extra: [String] = []) {
        app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"] + extra
        if let size = ProcessInfo.processInfo.environment["TEXT_SIZE"], !size.isEmpty {
            app.launchArguments += ["-UIPreferredContentSizeCategoryName", size]
        }
        app.launch()
        Thread.sleep(forTimeInterval: 3)
    }
    @MainActor private func tab(_ title: String) {
        let bar = app.tabBars.buttons[title].firstMatch
        if bar.waitForExistence(timeout: 20) { bar.tap() } else { app.buttons[title].firstMatch.tap() }
    }
    /// 見えるところまで送ってから押す
    @MainActor private func press(_ predicate: String) {
        // シートの後ろにも同じ名前のボタンがあるので、押せるものだけを選ぶ
        for _ in 0..<8 {
            let found = app.buttons.matching(NSPredicate(format: predicate)).allElementsBoundByIndex
            if let button = found.last(where: { $0.isHittable }) { return button.tap() }
            app.swipeUp(velocity: .slow)
        }
        XCTFail("ボタンが無い: \(predicate)")
    }
    @MainActor private func shoot(_ name: String) {
        Thread.sleep(forTimeInterval: 1.5)
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }
}
