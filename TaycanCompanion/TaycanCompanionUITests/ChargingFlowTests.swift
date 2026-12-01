import XCTest

final class ChargingFlowTests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    @MainActor func testStartAndStopCharging() {
        let app = XCUIApplication.taycanCompanion(speed: "fast")
        app.launch()
        XCTAssertTrue(app.waitForSections())
        app.open("Charging")
        let start = app.buttons["Start charging"].firstMatch
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        start.tap()
        let stop = app.buttons["Stop charging"].firstMatch
        XCTAssertTrue(stop.waitForExistence(timeout: 10))
        stop.tap()
        XCTAssertTrue(app.buttons["Start charging"].firstMatch.waitForExistence(timeout: 10))
    }
}
