import XCTest

final class OfflineFlowTests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    @MainActor func testOfflineShowsTheSavedReading() {
        let first = XCUIApplication.taycanCompanion()
        first.launch()
        XCTAssertTrue(first.waitForSections())
        first.open("Vehicle")
        XCTAssertTrue(first.staticTexts["78%"].waitForExistence(timeout: 10))
        first.terminate()
        let app = XCUIApplication.taycanCompanion(reset: false, network: "offline")
        app.launch()
        XCTAssertTrue(app.waitForSections())
        app.open("Vehicle")
        XCTAssertTrue(
            app.element(containing: "Offline. Showing the reading from").waitForExistence(
                timeout: 10))
    }

    @MainActor func testOfflineWithoutASavedReadingFails() {
        let app = XCUIApplication.taycanCompanion(network: "offline")
        app.launch()
        XCTAssertTrue(app.waitForSections())
        app.open("Vehicle")
        XCTAssertTrue(
            app.element(containing: "Couldn't reach your car").waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["Try Again"].firstMatch.exists)
    }
}
