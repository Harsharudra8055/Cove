import XCTest
final class LoginFlow: XCTestCase {
    @MainActor func testLogin() {
        let app = XCUIApplication()
        app.launchArguments = ["-fixtureUsers"]
        app.launch()
        let fill = app.buttons["Choose demo user"]
        XCTAssertTrue(fill.waitForExistence(timeout: 12))
        capture("Login")
        XCTAssertFalse(app.tabBars.firstMatch.exists)
        app.buttons["Log in"].tap()
        XCTAssertTrue(app.staticTexts["Enter your username or ID."].waitForExistence(timeout: 5))
        fill.tap()
        app.buttons["10 · Sam.Jones"].tap()
        XCTAssertEqual(app.textFields.firstMatch.value as? String, "Sam.Jones")
        app.buttons["Log in"].tap()
        XCTAssertTrue(app.tabBars.buttons["Home"].waitForExistence(timeout: 15), app.debugDescription)
        XCTAssertTrue(app.staticTexts["Sam Jones"].waitForExistence(timeout: 5))
        let total = app.staticTexts["£18,000.00"]
        XCTAssertTrue(total.waitForExistence(timeout: 5))
        capture("Home")
        app.buttons["Hide balances"].tap()
        XCTAssertFalse(total.exists)
        let current = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Current Account")).firstMatch
        XCTAssertTrue(current.waitForExistence(timeout: 5))
        current.tap()
        XCTAssertTrue(app.staticTexts["Balance hidden"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["£5,250.00"].exists)
        app.navigationBars.buttons.firstMatch.tap()
        app.buttons["Show balances"].tap()
        XCTAssertTrue(total.waitForExistence(timeout: 5))
        for tab in ["Payments", "Cards", "Profile"] {
            let button = app.tabBars.buttons[tab]
            button.tap()
            XCTAssertTrue(button.isSelected)
        }
        XCTAssertTrue(app.staticTexts["sam@example.org"].waitForExistence(timeout: 5))
        capture("Profile")
        app.buttons["Log out"].tap()
        XCTAssertTrue(fill.waitForExistence(timeout: 10))
    }

    @MainActor private func capture(_ name: String) {
        let image = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        image.name = name
        image.lifetime = .keepAlways
        add(image)
    }
}
