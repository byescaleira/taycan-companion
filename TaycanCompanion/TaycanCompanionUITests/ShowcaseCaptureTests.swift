import XCTest

final class ShowcaseCaptureTests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    @MainActor private var device: String {
        XCUIApplication().windowWidth < 700 ? "iphone" : "ipad"
    }

    @MainActor private func capture(_ name: String) {
        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "showcase-\(name)"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    @MainActor private func launched(_ appearance: XCUIDevice.Appearance = .light)
        -> XCUIApplication
    {
        XCUIDevice.shared.appearance = appearance
        let app = XCUIApplication.taycanCompanion()
        app.launch()
        XCTAssertTrue(app.waitForSections())
        return app
    }

    @MainActor func testPhoneTabs() throws {
        let app = launched()
        try XCTSkipIf(app.windowWidth >= 700, "Phone captures only")
        app.open("Vehicle")
        XCTAssertTrue(app.staticTexts["78%"].waitForExistence(timeout: 10))
        capture("iphone-vehicle-light")
        app.open("Charging")
        XCTAssertTrue(app.buttons["Start charging"].firstMatch.waitForExistence(timeout: 10))
        capture("iphone-charging-light")
        app.open("Trips")
        XCTAssertTrue(app.staticTexts["Recent trips"].waitForExistence(timeout: 10))
        capture("iphone-trips-light")
        app.open("Map")
        let reach = app.buttons["Can I make it?"].firstMatch
        XCTAssertTrue(reach.waitForExistence(timeout: 10))
        capture("iphone-map-light")
        reach.tap()
        let madrid = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Madrid"))
            .firstMatch
        XCTAssertTrue(madrid.waitForExistence(timeout: 10))
        madrid.tap()
        XCTAssertTrue(app.element(containing: "Charging stop needed").waitForExistence(timeout: 5))
        capture("iphone-reach-light")
    }

    @MainActor func testPhoneDark() throws {
        let app = launched(.dark)
        try XCTSkipIf(app.windowWidth >= 700, "Phone captures only")
        app.open("Vehicle")
        XCTAssertTrue(app.staticTexts["78%"].waitForExistence(timeout: 10))
        capture("iphone-vehicle-dark")
        XCUIDevice.shared.appearance = .light
    }

    @MainActor func testPadSideBySide() throws {
        let app = launched()
        try XCTSkipIf(app.windowWidth < 700, "iPad captures only")
        app.open("Trips")
        let trip = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Home → Office"))
            .firstMatch
        XCTAssertTrue(trip.waitForExistence(timeout: 10))
        trip.tap()
        XCTAssertTrue(app.element(containing: "Distance").waitForExistence(timeout: 5))
        capture("ipad-trips-light")
        app.open("Map")
        XCTAssertTrue(app.element(containing: "Glòries Fast Hub").waitForExistence(timeout: 10))
        capture("ipad-map-light")
    }
}
