import XCTest

/// ストア用の 4 枚を、本物の画面を人と同じ順に押して撮る。見本は `ShotsApp` が入れる。
final class StoreScreenshots: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testSigns() {
        launch()
        expectText("label CONTAINS '余裕 43 パーセント'")
        shoot("1-signs")
    }

    @MainActor
    func testSetup() {
        launch(["-NoSample"])
        tapButton("label == '朝活（話す・書く）'")
        tapButton("label == '昼に 10 分散歩'")
        shoot("2-setup")
    }

    @MainActor
    func testQuit() {
        launch()
        openTab("やめる")
        tapButton("label BEGINSWITH '夜のメール返信'")
        expectText("label == '「夜のメール返信」を今週やめる'")
        shoot("3-quit")
    }

    @MainActor
    func testRules() {
        launch()
        openTab("マイルール")
        expectText("label CONTAINS '今日はしない'")
        shoot("4-rules")
    }


    @MainActor
    private func launch(_ extra: [String] = []) {
        XCUIDevice.shared.orientation = .portrait
        app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"] + extra
        app.launch()
    }

    /// 下のタブ（iPad では上に出る）を押す
    @MainActor
    private func openTab(_ title: String) {
        let inBar = app.tabBars.buttons[title].firstMatch
        if inBar.waitForExistence(timeout: 60) { inBar.tap() } else { tapButton("label == '\(title)'") }
    }

    @MainActor
    private func tapButton(_ predicate: String) {
        let button = app.buttons.matching(NSPredicate(format: predicate)).firstMatch
        guard button.waitForExistence(timeout: 10) else { return fail("ボタンが無い: \(predicate)") }
        button.tap()
    }

    /// 欄に書く。`label` は欄の読み上げ名か、薄い字の例
    @MainActor
    private func write(_ text: String, into label: String) {
        let match = NSPredicate(format: "label == %@ OR placeholderValue == %@", label, label)
        let field = app.descendants(matching: .any)
            .matching(NSCompoundPredicate(andPredicateWithSubpredicates: [match, NSPredicate(format: "elementType IN {49, 52}")])).firstMatch
        guard field.waitForExistence(timeout: 10) else { return fail("欄が無い: \(label)") }
        field.tap()
        field.typeText(text)
    }

    @MainActor
    private func shoot(_ name: String) {
        // キーボードが閉じて、画面の切り替わりが終わるのを待つ
        for _ in 0..<15 where app.keyboards.count > 0 { Thread.sleep(forTimeInterval: 1) }
        Thread.sleep(forTimeInterval: 2)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// 止まったときの画面と、出ている部品の名前を残す
    @MainActor
    private func fail(_ message: String) {
        shoot("failure")
        let labels = (app.buttons.allElementsBoundByIndex + app.staticTexts.allElementsBoundByIndex).map(\.label)
        XCTFail("\(message) / 画面: \(labels)")
    }

    @MainActor
    private func expectText(_ predicate: String) {
        let text = app.descendants(matching: .any).matching(NSPredicate(format: predicate)).firstMatch
        if !text.waitForExistence(timeout: 10) { fail("文字が無い: \(predicate)") }
    }
}
