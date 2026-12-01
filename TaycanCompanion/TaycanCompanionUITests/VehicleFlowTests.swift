import XCTest

final class VehicleFlowTests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    @MainActor func testSwitchingTheCarKeepsItAcrossTabs() {
        let app = XCUIApplication.taycanCompanion()
        app.launch()
        XCTAssertTrue(app.waitForSections())
        app.open("Vehicle")
        XCTAssertTrue(app.staticTexts["78%"].waitForExistence(timeout: 10))
        app.tapTitle("Taycan 4S")
        let macan = app.buttons["Macan 4 Electric"].firstMatch
        XCTAssertTrue(macan.waitForExistence(timeout: 5))
        macan.tap()
        XCTAssertTrue(app.navigationBars["Macan 4 Electric"].waitForExistence(timeout: 10))
        app.open("Charging")
        XCTAssertTrue(app.navigationBars["Macan 4 Electric"].waitForExistence(timeout: 10))
    }
}
