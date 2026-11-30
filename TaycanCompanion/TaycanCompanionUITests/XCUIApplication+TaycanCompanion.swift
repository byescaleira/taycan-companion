import XCTest

@MainActor
extension XCUIApplication {
    static func taycanCompanion(
        reset: Bool = true, network: String? = nil, speed: String? = nil,
        locale: String = "en_US"
    ) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(en)", "-AppleLocale", locale]
        if reset { app.launchArguments += ["-taycancompanion.test.reset", "YES"] }
        if let network { app.launchArguments += ["-taycancompanion.test.network", network] }
        if let speed { app.launchArguments += ["-taycancompanion.test.speed", speed] }
        return app
    }

    var windowWidth: CGFloat {
        windows.firstMatch.frame.width
    }

    func waitForSections() -> Bool {
        buttons["Settings"].firstMatch.waitForExistence(timeout: 30)
    }

    func open(_ tab: String) {
        buttons[tab].firstMatch.tap()
    }

    func element(containing text: String) -> XCUIElement {
        descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    func tapTitle(_ title: String) {
        let button = navigationBars.buttons
            .matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch
        if button.waitForExistence(timeout: 5) {
            button.tap()
        } else {
            navigationBars.staticTexts[title].firstMatch.tap()
        }
    }

    #if !os(tvOS)
        func openSettings() -> Bool {
            buttons["Settings"].firstMatch.tap()
            return navigationBars["Settings"].waitForExistence(timeout: 10)
        }
    #endif
}
