import XCTest

/// 見た目を確かめるための一時的な撮影（PR に入れる前に消す）
final class DesignCheck: XCTestCase {
    private var app: XCUIApplication!
    override func setUp() { continueAfterFailure = true }

    @MainActor func testSigns() {
        launch()
        shoot("signs")
        app.buttons["朝活（話す・書く）"].firstMatch.tap()
        shoot("signs-checked")
        app.swipeUp()
        shoot("signs-bottom")
    }
    @MainActor func testEdit() {
        launch()
        app.buttons["編集"].firstMatch.tap()
        shoot("edit")
        app.buttons.matching(NSPredicate(format: "label CONTAINS '朝活'")).firstMatch.tap()
        shoot("rename")
    }
    @MainActor func testSetup() {
        launch(["-NoSample"])
        shoot("setup")
        app.buttons["朝活（話す・書く）"].firstMatch.tap()
        app.swipeUp()
        shoot("setup-bottom")
        app.buttons["このサインで始める"].firstMatch.tap()
        shoot("signs-first-day")
        tab("やめる"); shoot("quit-empty")
        tab("マイルール"); shoot("rules-empty")
    }
    @MainActor func testQuit() {
        launch()
        tab("やめる")
        shoot("quit")
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH '夜のメール返信'")).firstMatch.tap()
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
        app.buttons["余裕あり"].firstMatch.tap()
        shoot("rules-ample")
        app.buttons["マイルールを足す"].firstMatch.tap()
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
    @MainActor private func shoot(_ name: String) {
        Thread.sleep(forTimeInterval: 1.5)
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }
}
