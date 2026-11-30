import XCTest

final class MapFlowTests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    @MainActor func testListSheetAndReachToMadrid() {
        let app = XCUIApplication.taycanCompanion()
        app.launch()
        XCTAssertTrue(app.waitForSections())
        app.open("Map")
        let list = app.buttons["List"].firstMatch
        XCTAssertTrue(list.waitForExistence(timeout: 10))
        list.tap()
        let glories = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH %@", "Glòries Fast Hub")
        )
        .firstMatch
        XCTAssertTrue(glories.waitForExistence(timeout: 10))
        glories.tap()
        XCTAssertTrue(app.element(containing: "Fast (DC)").waitForExistence(timeout: 5))
        app.buttons["Done"].firstMatch.tap()
        let reach = app.buttons["Can I make it?"].firstMatch
        XCTAssertTrue(reach.waitForExistence(timeout: 5))
        reach.tap()
        let madrid = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Madrid"))
            .firstMatch
        XCTAssertTrue(madrid.waitForExistence(timeout: 10))
        madrid.tap()
        XCTAssertTrue(app.element(containing: "Charging stop needed").waitForExistence(timeout: 5))
        XCTAssertTrue(app.element(containing: "Zaragoza A-2 Fast").exists)
    }
}
