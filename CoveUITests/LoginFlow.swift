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
        let screens = [
            ("Payments", "Transfers are unavailable in this demo."),
            ("Cards", "Card controls are unavailable in this demo."),
            ("Profile", "sam@example.org")
        ]
        for (tab, content) in screens {
            let button = app.tabBars.buttons[tab]
            XCTAssertTrue(button.wait(for: \.isHittable, toEqual: true, timeout: 5))
            button.tap()
            XCTAssertTrue(app.staticTexts[content].waitForExistence(timeout: 10))
            XCTAssertTrue(button.isSelected)
        }
        capture("Profile")
        app.buttons["Log out"].tap()
        XCTAssertTrue(fill.waitForExistence(timeout: 10))
    }

    @MainActor func testManualLoginAndNetworkRecovery() {
        let app = XCUIApplication()
        app.launchArguments = ["-fixtureUsers", "-failFirstRequest"]
        app.launch()
        XCTAssertTrue(app.buttons["Retry"].waitForExistence(timeout: 15))

        let name = app.textFields.firstMatch
        name.tap()
        name.typeText("testuser")
        let password = app.secureTextFields.firstMatch
        password.tap()
        password.typeText("Password123\n")

        XCTAssertTrue(app.tabBars.buttons["Home"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["£18,000.00"].exists)
        app.buttons["Retry"].tap()
        XCTAssertTrue(app.staticTexts["Alex Lee"].waitForExistence(timeout: 5))
        app.tabBars.buttons["Profile"].tap()
        XCTAssertTrue(app.staticTexts["alex@example.org"].waitForExistence(timeout: 5))
        app.buttons["Log out"].tap()
        XCTAssertTrue(app.buttons["Log in"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.tabBars.firstMatch.exists)
    }

    @MainActor private func capture(_ name: String) {
        let image = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        image.name = name
        image.lifetime = .keepAlways
        add(image)
    }
}
