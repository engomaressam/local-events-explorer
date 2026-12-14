import XCTest

/// Walks through the app as a user would: search, save, map, saved list, detail, delete, relaunch.
/// Each step saves a screenshot (kept in the test report, and written to SCREENSHOT_DIR when set).
final class LocalEventsExplorerUITests: XCTestCase {

    private let coldplay = "Coldplay - Music of the Spheres Tour"
    private let hamilton = "Hamilton"

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testEventsMapSavedAndDetailScreens() throws {
        let app = XCUIApplication()
        app.launch()

        // Events tab: every event loads on launch.
        let cityField = app.textFields["Enter city (e.g., Dallas)"]
        XCTAssertTrue(cityField.waitForExistence(timeout: 30))
        XCTAssertTrue(app.staticTexts["20 upcoming events in Texas"].waitForExistence(timeout: 30))
        settle()
        snap("01-events-all")

        // Search by city.
        cityField.tap()
        cityField.typeText("Dallas")
        app.buttons["Find Events"].tap()
        snap("02-events-loading", wait: 0.3)
        XCTAssertTrue(app.staticTexts["10 events in Dallas"].waitForExistence(timeout: 30))
        XCTAssertTrue(app.staticTexts[coldplay].waitForExistence(timeout: 10))
        XCTAssertFalse(app.staticTexts["Houston Rockets vs Golden State Warriors"].exists)
        settle()
        snap("03-events-dallas")

        // Save two events; the button turns into "Saved".
        app.buttons["Save \(coldplay)"].tap()
        XCTAssertTrue(app.buttons["Remove \(coldplay) from saved events"].waitForExistence(timeout: 5))
        let saveHamilton = app.buttons["Save \(hamilton)"]
        XCTAssertTrue(saveHamilton.waitForExistence(timeout: 5))
        scrollGently(app)
        saveHamilton.tap()
        XCTAssertTrue(app.buttons["Remove \(hamilton) from saved events"].waitForExistence(timeout: 5))
        settle()
        snap("04-events-saved")

        // Clear the city so the map shows every city's events.
        app.swipeDown()
        cityField.tap()
        cityField.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 8))
        app.buttons["Find Events"].tap()
        XCTAssertTrue(app.staticTexts["20 upcoming events in Texas"].waitForExistence(timeout: 30))

        // Map tab: annotations, styles, my location.
        app.tabBars.buttons["Map"].tap()
        XCTAssertTrue(app.buttons["My Location"].waitForExistence(timeout: 10))
        settle(4)
        snap("05-map-standard")
        app.buttons["Hybrid"].tap()
        settle(4)
        snap("06-map-hybrid")
        app.buttons["Standard"].tap()
        app.buttons["My Location"].tap()
        allowLocationIfAsked()
        settle(4)
        snap("07-map-my-location")

        // Saved tab: both saved events, newest first.
        app.tabBars.buttons["Saved"].tap()
        XCTAssertTrue(app.staticTexts[hamilton].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts[coldplay].exists)
        settle()
        snap("08-saved-list")

        // Detail screen: chart, chart selection, AI tips (fallback on the Simulator).
        app.staticTexts[coldplay].tap()
        let chartTitle = app.staticTexts["Ticket Price Trend"]
        XCTAssertTrue(chartTitle.waitForExistence(timeout: 10))
        settle(2)
        snap("09-detail")
        // Touch and drag along the chart to pick a day; the picked day stays highlighted.
        scrollGently(app, by: 300, from: 0.45)
        settle(1)
        let frame = chartTitle.frame
        let origin = app.coordinate(withNormalizedOffset: .zero)
        let start = origin.withOffset(CGVector(dx: frame.minX + 120, dy: frame.maxY + 190))
        let end = origin.withOffset(CGVector(dx: frame.minX + 250, dy: frame.maxY + 190))
        start.press(forDuration: 0.5, thenDragTo: end)
        settle()
        snap("10-detail-chart-selection")
        app.swipeUp()
        app.buttons["Generate Tips"].tap()
        snap("11-detail-generating", wait: 0.3)
        XCTAssertTrue(app.staticTexts["What to wear"].waitForExistence(timeout: 60))
        app.swipeUp()
        settle()
        snap("12-detail-tips")

        // Back to the list; search saved events, then swipe to delete the match.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        let search = app.searchFields["Search saved events"]
        XCTAssertTrue(search.waitForExistence(timeout: 10))
        search.tap()
        search.typeText("ham")
        XCTAssertTrue(app.staticTexts[hamilton].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts[coldplay].exists)
        settle()
        snap("13-saved-search")
        let hamiltonRow = app.cells.containing(.staticText, identifier: hamilton).firstMatch
        hamiltonRow.swipeLeft()
        app.buttons["Delete"].tap()
        XCTAssertTrue(waitForDisappearance(app.staticTexts[hamilton]))
        settle()
        snap("14-saved-after-delete")

        // Relaunch: Coldplay is still saved, Hamilton is gone.
        app.terminate()
        app.launch()
        app.tabBars.buttons["Saved"].tap()
        XCTAssertTrue(app.staticTexts[coldplay].waitForExistence(timeout: 10))
        XCTAssertFalse(app.staticTexts[hamilton].exists)
        settle()
        snap("15-saved-after-relaunch")
    }

    // MARK: - Helpers

    @MainActor
    private func allowLocationIfAsked() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for label in ["Allow While Using App", "Allow Once", "Allow"] {
            let button = springboard.buttons[label]
            if button.waitForExistence(timeout: 2) {
                button.tap()
                return
            }
        }
    }

    @MainActor
    private func waitForDisappearance(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element)
        return XCTWaiter().wait(for: [gone], timeout: timeout) == .completed
    }

    /// Scrolls the content up by about `points` without flinging it to the end.
    @MainActor
    private func scrollGently(_ app: XCUIApplication, by points: CGFloat = 250, from height: CGFloat = 0.75) {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: height))
        start.press(forDuration: 0.1, thenDragTo: start.withOffset(CGVector(dx: 0, dy: -points)))
    }

    private func settle(_ seconds: TimeInterval = 1.5) {
        Thread.sleep(forTimeInterval: seconds)
    }

    @MainActor
    private func snap(_ name: String, wait seconds: TimeInterval = 0) {
        if seconds > 0 {
            settle(seconds)
        }
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        if let dir = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] {
            let url = URL(fileURLWithPath: dir).appendingPathComponent("\(name).png")
            try? screenshot.pngRepresentation.write(to: url)
        }
    }
}
