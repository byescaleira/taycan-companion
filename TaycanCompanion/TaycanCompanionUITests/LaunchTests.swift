import XCTest

final class LaunchTests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    @MainActor func testLaunchShowsEveryTabAndOpensSettings() {
        let app = XCUIApplication.taycanCompanion(reset: true)
        app.launch()
        XCTAssertTrue(app.waitForSections())
        for tab in ["Vehicle", "Charging", "Trips", "Map", "Settings"] {
            XCTAssertTrue(app.buttons[tab].firstMatch.exists, tab)
        }
        capture(app, "vehicle")
        #if !os(tvOS)
            XCTAssertTrue(app.openSettings())
            capture(app, "settings")
        #endif
    }

    @MainActor private func capture(_ app: XCUIApplication, _ name: String) {
        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "\(name)-\(Int(app.windowWidth))pt"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}
