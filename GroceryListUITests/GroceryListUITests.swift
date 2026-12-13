import XCTest

@MainActor
final class GroceryListUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launchArguments = ["-uiTesting", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
    }

    func testShoppingTrip() {
        let emptyList = app.staticTexts["Your list is empty"]
        XCTAssertTrue(emptyList.waitForExistence(timeout: 3))
        XCTAssertEqual(app.cells.count, 0)
        XCTAssertFalse(app.buttons["Share list"].exists)
        capture("Empty")
        app.buttons["Type"].tap()
        let field = app.textFields["Grocery items"]
        XCTAssertTrue(field.waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["Add item"].isEnabled)
        field.tap()
        let isTablet = app.windows.firstMatch.frame.width > 750
        let extraItems = isTablet ? ", Tomato paste, Olive oil, Baby spinach, Peaches, Eggs and Penne" : ""
        field.typeText("Bananas, Sourdough, Oat milk, Avocados, Greek yogurt, Coffee beans and Strawberries" + extraItems)
        let save = app.buttons[isTablet ? "Add 13 items" : "Add 7 items"]
        XCTAssertTrue(save.waitForExistence(timeout: 3))
        if app.navigationBars.buttons["Hide keyboard"].exists {
            app.navigationBars.buttons["Hide keyboard"].tap()
        }
        XCTAssertTrue(app.navigationBars.buttons["Hide keyboard"].waitForNonExistence(timeout: 3))
        capture("Review")
        save.tap()
        let bananas = app.buttons["Bananas"]
        XCTAssertTrue(bananas.waitForExistence(timeout: 3))
        bananas.tap()
        app.buttons["Sourdough"].tap()
        XCTAssertEqual(bananas.value as? String, "In cart")
        capture("Shopping")
        app.buttons["List actions"].tap()
        app.buttons["Reuse List"].tap()
        XCTAssertEqual(bananas.value as? String, "To buy")
        app.buttons["Options for Bananas"].tap()
        app.buttons["Delete"].firstMatch.tap()
        app.buttons["Undo"].tap()
        XCTAssertTrue(bananas.waitForExistence(timeout: 3))
        app.buttons["Options for Bananas"].tap()
        app.buttons["Edit"].firstMatch.tap()
        let name = app.textFields["Item name"]
        XCTAssertTrue(name.waitForExistence(timeout: 3))
        name.tap()
        name.typeText(" x4")
        app.buttons["Save"].tap()
        XCTAssertTrue(app.buttons["Bananas x4"].waitForExistence(timeout: 3))
        app.buttons["Bananas x4"].tap()
        app.buttons["List actions"].tap()
        app.buttons["Clear Cart"].tap()
        app.buttons["Clear Cart"].tap()
        XCTAssertTrue(app.buttons["Bananas x4"].waitForNonExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Sourdough"].exists)
        app.buttons["List actions"].tap()
        app.buttons["Clear List"].tap()
        if app.buttons["Cancel"].exists {
            app.buttons["Cancel"].tap()
            XCTAssertTrue(app.buttons["Sourdough"].exists)
            app.buttons["List actions"].tap()
            app.buttons["Clear List"].tap()
        }
        app.buttons["Clear List"].tap()
        XCTAssertTrue(emptyList.waitForExistence(timeout: 3))
    }

    #if targetEnvironment(simulator)
    func testVoicePermissionFallback() throws {
        app.buttons["Speak"].tap()
        let system = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let deny = system.alerts.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Don'")).firstMatch
        if deny.waitForExistence(timeout: 4) {
            deny.tap()
        }
        if app.buttons["Stop & review"].exists {
            app.buttons["Stop & review"].tap()
            throw XCTSkip("Simulator already authorized for dictation.")
        }
        let field = app.textFields["Grocery items"]
        XCTAssertTrue(field.waitForExistence(timeout: 6))
        capture("VoiceFallback")
        field.tap()
        field.typeText("Coffee")
        app.buttons["Add item"].tap()
        XCTAssertTrue(app.buttons["Coffee"].waitForExistence(timeout: 4))
    }
    #endif

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
