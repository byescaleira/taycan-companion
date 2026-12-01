import XCTest

final class TripsFlowTests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    @MainActor func testOpenATripAndGoBack() {
        let app = XCUIApplication.taycanCompanion()
        app.launch()
        XCTAssertTrue(app.waitForSections())
        app.open("Trips")
        let trip = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Home → Office"))
            .firstMatch
        XCTAssertTrue(trip.waitForExistence(timeout: 10))
        trip.tap()
        XCTAssertTrue(app.element(containing: "Distance").waitForExistence(timeout: 5))
        XCTAssertTrue(app.element(containing: "Home → Office").exists)
        if app.navigationBars.buttons.firstMatch.exists, app.windowWidth < 700 {
            app.navigationBars.buttons.firstMatch.tap()
            XCTAssertTrue(app.staticTexts["Recent trips"].waitForExistence(timeout: 5))
        }
    }
}
