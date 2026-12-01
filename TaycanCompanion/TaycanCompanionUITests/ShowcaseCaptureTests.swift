import XCTest

final class ShowcaseCaptureTests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    @MainActor private func capture(_ name: String, of app: XCUIApplication) {
        let image =
            app.windowWidth >= 700
            ? app.windows.firstMatch.screenshot() : XCUIScreen.main.screenshot()
        let screenshot = XCTAttachment(screenshot: image)
        screenshot.name = "showcase-\(name)"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    @MainActor private func launched(_ appearance: String = "light") -> XCUIApplication {
        let app = XCUIApplication.taycanCompanion(locale: "en_IE")
        app.launchArguments += ["-taycancompanion.settings.appearance", appearance]
        app.launch()
        XCTAssertTrue(app.waitForSections())
        return app
    }

    @MainActor func testPhoneTabs() throws {
        let app = launched()
        try XCTSkipIf(app.windowWidth >= 700, "Phone captures only")
        app.open("Vehicle")
        XCTAssertTrue(app.staticTexts["78%"].waitForExistence(timeout: 10))
        let stage = app.descendants(matching: .any)["3D model of the Taycan 4S"]
        XCTAssertTrue(stage.waitForExistence(timeout: 10))
        _ = XCTWaiter.wait(for: [XCTestExpectation(description: "The 3D model loads")], timeout: 4)
        capture("iphone-vehicle-light", of: app)
        capture("iphone-vehicle-stage-light", of: app)
        app.open("Charging")
        XCTAssertTrue(app.buttons["Start charging"].firstMatch.waitForExistence(timeout: 10))
        capture("iphone-charging-light", of: app)
        app.open("Trips")
        XCTAssertTrue(app.staticTexts["Recent trips"].waitForExistence(timeout: 10))
        capture("iphone-trips-light", of: app)
        app.open("Map")
        let reach = app.buttons["Can I make it?"].firstMatch
        XCTAssertTrue(reach.waitForExistence(timeout: 10))
        capture("iphone-map-light", of: app)
        reach.tap()
        let madrid = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Madrid"))
            .firstMatch
        XCTAssertTrue(madrid.waitForExistence(timeout: 10))
        madrid.tap()
        XCTAssertTrue(app.element(containing: "Charging stop needed").waitForExistence(timeout: 5))
        capture("iphone-reach-light", of: app)
    }

    @MainActor func testPhoneDark() throws {
        let app = launched("dark")
        try XCTSkipIf(app.windowWidth >= 700, "Phone captures only")
        app.open("Vehicle")
        XCTAssertTrue(app.staticTexts["78%"].waitForExistence(timeout: 10))
        capture("iphone-vehicle-dark", of: app)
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
        capture("ipad-trips-light", of: app)
        app.terminate()
        let map = launched()
        map.open("Map")
        XCTAssertTrue(map.element(containing: "Glòries Fast Hub").waitForExistence(timeout: 10))
        capture("ipad-map-light", of: map)
    }
}
