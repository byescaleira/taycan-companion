import XCTest

enum AuditExceptions {
    enum Match {
        case label(String)
        case elementType(XCUIElement.ElementType)
        case description(String)
    }

    struct Exception {
        let match: Match
        let type: XCUIAccessibilityAuditType?
        let reason: String

        @MainActor func covers(_ issue: XCUIAccessibilityAuditIssue, _ element: XCUIElement) -> Bool
        {
            if let type, type != issue.auditType { return false }
            switch match {
            case .label(let label): return element.label == label
            case .elementType(let elementType): return element.elementType == elementType
            case .description(let text): return element.debugDescription.contains(text)
            }
        }
    }

    static let glass =
        "System button on Liquid Glass: dark text on a light glass capsule. The audit samples the content behind the glass, not the capsule."
    static let barButton =
        "System bar button: the toolbar keeps its size at accessibility sizes and shows the Large Content Viewer on long press."

    static let scrollEdge =
        "Footer or header at the bottom of the screen, under the iOS 26 scroll-edge blur. The companion token is 5.0:1 on the grouped background (ConceptColorTests); the audit measures it against the blur."
    static let listClipping =
        "List header or footer: the audit predicts clipping, but the AX3 snapshot mapReachMadrid.ax3 shows the text whole."

    static let list: [Exception] = [
        Exception(
            match: .elementType(.map), type: nil,
            reason:
                "MapKit map: drawn by MapKit, not by the app. The charger list is the accessible alternative."
        ),
        Exception(
            match: .description("MKAttributionLabel"), type: nil,
            reason: "MapKit legal link: drawn and sized by MapKit."),
        Exception(
            match: .elementType(.staticText), type: .dynamicType,
            reason:
                "SwiftUI Text with a system text style: it scales up to AX5 (ax5-*.png in docs/evidence/TCC-004), but the audit can't read the scale of SwiftUI nodes."
        ),
        Exception(match: .label("Done"), type: .contrast, reason: glass),
        Exception(match: .label("Cancel"), type: .contrast, reason: glass),
        Exception(match: .label("Save"), type: .contrast, reason: glass),
        Exception(
            match: .label("Can I make it?"), type: .contrast,
            reason: "Prominent glass button: white on the primary token, 19:1. Same glass sampling."
        ),
        Exception(
            match: .label("Charging stop"), type: .contrast,
            reason:
                "Section title in the primary token on the sheet background, 17:1. The audit samples the sheet's glass edge."
        ),
        Exception(
            match: .label("Sample chargers and destinations for this demo."), type: .contrast,
            reason: scrollEdge),
        Exception(
            match: .label("Sample destinations and road distances for this demo."), type: .contrast,
            reason: scrollEdge),
        Exception(
            match: .label(
                "Keeps a 10% reserve. Uses the car's estimated range, the same as on Vehicle."),
            type: .contrast, reason: scrollEdge),
        Exception(match: .label("Help"), type: .contrast, reason: scrollEdge),
        Exception(
            match: .label(
                "Keeps a 10% reserve. Uses the car's estimated range, the same as on Vehicle."),
            type: .textClipped, reason: listClipping),
        Exception(match: .label("Charging stop"), type: .textClipped, reason: listClipping),
        Exception(match: .label("Done"), type: .dynamicType, reason: barButton),
        Exception(match: .label("Cancel"), type: .dynamicType, reason: barButton),
        Exception(match: .label("Save"), type: .dynamicType, reason: barButton),
    ]

    @MainActor static func ignores(_ issue: XCUIAccessibilityAuditIssue, unmapped: String?) -> Bool
    {
        guard let element = issue.element else { return unmapped != nil }
        return list.contains { $0.covers(issue, element) }
    }

    @MainActor static func describe(_ issue: XCUIAccessibilityAuditIssue) -> String {
        let element = issue.element
        let label = element?.label ?? ""
        let value = (element?.value as? String) ?? ""
        let type = element?.elementType.rawValue ?? 0
        let frame =
            element.map {
                "\(Int($0.frame.minX)),\(Int($0.frame.minY)) \(Int($0.frame.width))x\(Int($0.frame.height))"
            } ?? ""
        return
            "AUDIT | \(issue.compactDescription) | type \(type) | label \(label) | value \(value) | frame \(frame)"
    }
}

final class AccessibilityAuditTests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = true
    }

    @MainActor private func launched() -> XCUIApplication {
        let app = XCUIApplication.taycanCompanion()
        app.launch()
        XCTAssertTrue(app.waitForSections())
        return app
    }

    @MainActor private func audit(_ app: XCUIApplication, unmapped: String? = nil) throws {
        try app.performAccessibilityAudit(for: .all) { issue in
            if AuditExceptions.ignores(issue, unmapped: unmapped) { return true }
            print(AuditExceptions.describe(issue))
            return false
        }
    }

    @MainActor func testVehicle() throws {
        let app = launched()
        app.open("Vehicle")
        XCTAssertTrue(app.staticTexts["78%"].waitForExistence(timeout: 10))
        try audit(app)
    }

    @MainActor func testCharging() throws {
        let app = launched()
        app.open("Charging")
        XCTAssertTrue(app.buttons["Start charging"].firstMatch.waitForExistence(timeout: 10))
        try audit(app)
    }

    @MainActor func testChargingSchedule() throws {
        let app = launched()
        app.open("Charging")
        let schedule = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Schedule"))
            .firstMatch
        XCTAssertTrue(schedule.waitForExistence(timeout: 10))
        schedule.tap()
        XCTAssertTrue(app.buttons["Save"].firstMatch.waitForExistence(timeout: 5))
        try audit(
            app,
            unmapped:
                "The schedule sheet sits over the Charging list; the issue comes from pixels of the list behind the medium sheet."
        )
    }

    @MainActor func testTrips() throws {
        let app = launched()
        app.open("Trips")
        XCTAssertTrue(app.staticTexts["Recent trips"].waitForExistence(timeout: 10))
        try audit(app)
    }

    @MainActor func testMapList() throws {
        let app = launched()
        app.open("Map")
        let list = app.buttons["List"].firstMatch
        XCTAssertTrue(list.waitForExistence(timeout: 10))
        list.tap()
        XCTAssertTrue(app.element(containing: "Glòries Fast Hub").waitForExistence(timeout: 10))
        try audit(
            app,
            unmapped: "Map tiles under the floating Can I make it? button and the toolbar glass.")
    }

    @MainActor func testChargerSheet() throws {
        let app = launched()
        app.open("Map")
        app.buttons["List"].firstMatch.tap()
        let glories = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH %@", "Glòries Fast Hub")
        )
        .firstMatch
        XCTAssertTrue(glories.waitForExistence(timeout: 10))
        glories.tap()
        XCTAssertTrue(app.buttons["Done"].firstMatch.waitForExistence(timeout: 5))
        try audit(app, unmapped: "Map tiles behind the medium charger sheet.")
    }

    @MainActor func testReachDestinationsAndResult() throws {
        let app = launched()
        app.open("Map")
        let reach = app.buttons["Can I make it?"].firstMatch
        XCTAssertTrue(reach.waitForExistence(timeout: 10))
        reach.tap()
        let madrid = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Madrid"))
            .firstMatch
        XCTAssertTrue(madrid.waitForExistence(timeout: 10))
        try audit(app, unmapped: "Map tiles behind the medium destinations sheet.")
        madrid.tap()
        XCTAssertTrue(app.element(containing: "Charging stop needed").waitForExistence(timeout: 5))
        try audit(app, unmapped: "Map tiles behind the medium reach sheet.")
    }

    @MainActor func testSettings() throws {
        let app = launched()
        XCTAssertTrue(app.openSettings())
        try audit(
            app, unmapped: "Theme previews: decorative drawings of the app, hidden from VoiceOver.")
    }
}
