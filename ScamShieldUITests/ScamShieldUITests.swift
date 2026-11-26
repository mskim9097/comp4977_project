//
//  ScamShieldUITests.swift
//  ScamShieldUITests
//
//  Drives the app in the simulator through the main flows and saves a screenshot
//  of each screen as a test attachment (used for the report).
//

import XCTest

final class ScamShieldUITests: XCTestCase {

    private let phishing = "URGENT: Your bank account has been suspended. Verify your password within 24 hours at http://bit.ly/secure-login or it will be closed."
    private let delivery = "Your parcel could not be delivered. Reschedule here: http://post-track.top/ab12"

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launch(language: String = "en", region: String = "US") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(\(language))", "-AppleLocale", "\(language)_\(region)"]
        app.launch()
        return app
    }

    private func snap(_ name: String) {
        Thread.sleep(forTimeInterval: 1.0)   // let navigation animations finish
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func card(_ app: XCUIApplication, _ title: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch
    }

    private func enter(_ text: String, in app: XCUIApplication) {
        let editor = app.textViews.firstMatch
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        editor.tap()
        editor.typeText(text)
    }

    private func waitForResult(in app: XCUIApplication) {
        let risk = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'risk' OR label CONTAINS '위험도'")).firstMatch
        XCTAssertTrue(risk.waitForExistence(timeout: 90), "No result appeared")
    }

    private func back(_ app: XCUIApplication) {
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }

    func testEnglishFlow() throws {
        let app = launch()

        XCTAssertTrue(card(app, "Check a message").waitForExistence(timeout: 15))
        snap("01-home")

        card(app, "Check a message").tap()
        snap("02-check-empty")

        enter(phishing, in: app)
        snap("03-check-filled")
        app.buttons["Done"].tap()

        let check = app.buttons["Check this message"]
        XCTAssertTrue(check.isEnabled)
        check.tap()
        snap("04-check-loading")
        waitForResult(in: app)
        snap("05-result")

        app.swipeUp()
        snap("06-result-bottom")

        back(app)   // Check
        back(app)   // Home

        // Basic mode run
        app.switches.firstMatch.tap()
        snap("07-home-basic-mode")
        card(app, "Check a message").tap()
        enter(delivery, in: app)
        app.buttons["Done"].tap()
        app.buttons["Check this message"].tap()
        waitForResult(in: app)
        snap("08-result-basic")
        back(app)
        back(app)
        app.switches.firstMatch.tap()   // basic mode off again

        card(app, "History").tap()
        snap("09-history")
        app.buttons["High"].tap()
        snap("10-history-high")
        back(app)

        card(app, "How this AI feature works").tap()
        snap("11-how-it-works")
    }

    /// Tapping a History row must open the result once; one Back returns to History, a second Back to Home.
    func testHistoryRowNavigation() throws {
        let app = launch()

        // Make sure History has an entry. Basic mode answers instantly.
        XCTAssertTrue(card(app, "Check a message").waitForExistence(timeout: 15))
        app.switches.firstMatch.tap()
        card(app, "Check a message").tap()
        enter(delivery, in: app)
        app.buttons["Done"].tap()
        app.buttons["Check this message"].tap()
        waitForResult(in: app)
        back(app)
        back(app)
        app.switches.firstMatch.tap()

        card(app, "History").tap()
        XCTAssertTrue(app.navigationBars["History"].waitForExistence(timeout: 5))

        app.cells.firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Result"].waitForExistence(timeout: 5), "Tapping a row should open the result")
        snap("14-history-row-result")

        back(app)
        XCTAssertTrue(app.navigationBars["History"].waitForExistence(timeout: 5), "One Back should return to History")
        XCTAssertFalse(app.navigationBars["Result"].exists, "Result should not be left on the stack")

        back(app)
        XCTAssertTrue(app.navigationBars["ScamShield"].waitForExistence(timeout: 5), "Second Back should return to Home")
    }

    func testKoreanHome() throws {
        let app = launch(language: "ko", region: "KR")
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "메시지 검사")).firstMatch.waitForExistence(timeout: 15))
        snap("12-home-korean")
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "메시지 검사")).firstMatch.tap()
        snap("13-check-korean")
    }
}
