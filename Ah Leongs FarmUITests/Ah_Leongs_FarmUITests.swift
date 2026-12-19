//
//  Ah_Leongs_FarmUITests.swift
//  Ah Leongs FarmUITests
//
//  Created by Jerry Leong on 13/3/25.
//

import XCTest

final class Ah_Leongs_FarmUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testExample() throws {
        // UI tests must launch the application that they test.
        let app = XCUIApplication()
        app.launch()

        // Use XCTAssert and related functions to verify your tests produce the correct results.
    }

    @MainActor
    func testInterfaceOrientationByDevice() {
        let device = XCUIDevice.shared
        device.orientation = .portrait
        defer { device.orientation = .portrait }

        let app = XCUIApplication()
        app.launch()
        let newGame = app.buttons["New Game"]
        XCTAssertTrue(newGame.waitForExistence(timeout: 5))

        let expectsPortrait = UIDevice.current.userInterfaceIdiom == .pad
        let window = app.windows.firstMatch
        XCTAssertEqual(window.frame.height > window.frame.width, expectsPortrait)

        newGame.tap()
        let market = app.buttons["Market"]
        XCTAssertTrue(market.waitForExistence(timeout: 5))
        XCTAssertTrue(market.isHittable)

        device.orientation = .landscapeRight
        XCTAssertGreaterThan(window.frame.width, window.frame.height)
        XCTAssertTrue(market.isHittable)

        device.orientation = .portrait
        XCTAssertEqual(window.frame.height > window.frame.width, expectsPortrait)
        market.tap()
        XCTAssertTrue(app.staticTexts["Market"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testFarmMarketQuestsAndSavedGame() {
        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }

        let app = XCUIApplication()
        app.launch()

        let newGame = app.buttons["New Game"]
        let loadGame = app.buttons["Load Game"]
        let privacyPolicy = app.buttons["Privacy Policy"]
        XCTAssertTrue(newGame.waitForExistence(timeout: 5))
        XCTAssertTrue(privacyPolicy.isHittable)

        loadGame.tap()
        let sessionList = app.collectionViews.firstMatch
        XCTAssertTrue(sessionList.waitForExistence(timeout: 5))
        let previousSessions = Set(sessionList.cells.staticTexts.allElementsBoundByIndex.map(\.label))
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.1)).tap()
        XCTAssertTrue(sessionList.waitForNonExistence(timeout: 5))
        newGame.tap()

        let nextDay = app.buttons["Next Day"]
        XCTAssertTrue(nextDay.waitForExistence(timeout: 5))
        let plot = app.coordinate(withNormalizedOffset: CGVector(dx: 0.53, dy: 0.54))
        let outsidePlotActions = app.coordinate(withNormalizedOffset: CGVector(dx: 0.55, dy: 0.25))
        plot.press(forDuration: 0.7)
        app.buttons["Add Plot"].tap()
        plot.tap()
        app.buttons["Add Crop"].tap()
        let seed = app.collectionViews.cells.firstMatch
        XCTAssertTrue(seed.waitForExistence(timeout: 5))
        seed.tap()

        plot.tap()
        app.buttons["Use Fertiliser"].tap()
        let fertiliser = app.collectionViews.cells.firstMatch
        XCTAssertTrue(fertiliser.waitForExistence(timeout: 5))
        fertiliser.tap()

        let harvest = app.buttons["Harvest Crop"]
        plot.tap()
        XCTAssertTrue(harvest.waitForExistence(timeout: 5))
        for _ in 0..<8 {
            if harvest.isEnabled {
                break
            }
            app.buttons["Water Plot"].tap()
            outsidePlotActions.tap()
            nextDay.tap()
            plot.tap()
            XCTAssertTrue(harvest.waitForExistence(timeout: 5))
        }
        XCTAssertTrue(harvest.isEnabled, "The watered and fertilised crop should be ready to harvest.")
        outsidePlotActions.tap()
        captureScreenshot("Farm")
        plot.tap()
        harvest.tap()

        app.buttons["Market"].tap()
        XCTAssertTrue(app.staticTexts["Market"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.segmentedControls.buttons["Sell"].isHittable)
        captureScreenshot("Market")
        app.buttons["X"].tap()

        app.buttons["Quests"].tap()
        XCTAssertTrue(app.staticTexts["Quests"].waitForExistence(timeout: 5))
        captureScreenshot("Quests")
        app.buttons["X"].tap()

        nextDay.tap()
        app.buttons["Quit"].tap()
        app.alerts.buttons["Quit"].tap()
        XCTAssertTrue(loadGame.waitForExistence(timeout: 5))
        loadGame.tap()
        XCTAssertTrue(sessionList.waitForExistence(timeout: 5))
        let sessions = sessionList.cells.staticTexts.allElementsBoundByIndex
        guard let savedSession = sessions.first(where: { !previousSessions.contains($0.label) }) else {
            XCTFail("The new farm did not appear in Load Game.")
            return
        }
        savedSession.tap()
        XCTAssertTrue(nextDay.waitForExistence(timeout: 5))
    }

    @MainActor
    private func captureScreenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 7.0, *) {
            // This measures how long it takes to launch your application.
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }
}
