import XCTest
final class LoginFlow: XCTestCase {
    @MainActor func testLogin() {
        let app = XCUIApplication()
        app.launch()
        let fill = app.buttons["Fill demo credentials"]
        XCTAssertTrue(fill.waitForExistence(timeout: 12))
        fill.tap()
        app.buttons["Log in"].tap()
        XCTAssertTrue(app.tabBars.buttons["Home"].waitForExistence(timeout: 15), app.debugDescription)
        for tab in ["Payments", "Cards", "Profile"] {
            let button = app.tabBars.buttons[tab]
            button.tap()
            XCTAssertTrue(button.isSelected)
        }
        app.buttons["Log out"].tap()
        XCTAssertTrue(fill.waitForExistence(timeout: 10))
    }
}
