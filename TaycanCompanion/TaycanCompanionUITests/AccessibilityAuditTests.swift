import XCTest

enum AuditExceptions {
    struct Exception {
        let label: String
        let type: XCUIAccessibilityAuditType
        let reason: String
    }

    static let glass =
        "System button on Liquid Glass: dark text on a light glass capsule. The audit samples the content behind the glass, not the capsule."
    static let swiftUIText =
        "SwiftUI Text with a system text style scales with Dynamic Type; the audit can't read the scale of SwiftUI nodes. Proved by the AX3 snapshots and the AX5 pass in qa.md."
    static let unmapped =
        "Issue with no element: the audit found it in pixels it can't map to the tree, such as the map behind a medium sheet and the decorative theme previews hidden from VoiceOver."
    static let barButton =
        "System bar button: the toolbar keeps its size at accessibility sizes and shows the Large Content Viewer on long press."

    static let list: [Exception] = [
        Exception(label: "Done", type: .contrast, reason: glass),
        Exception(label: "Cancel", type: .contrast, reason: glass),
        Exception(label: "Save", type: .contrast, reason: glass),
        Exception(
            label: "Can I make it?", type: .contrast,
            reason: "Prominent glass button: white on the primary token, 19:1. Same glass sampling."
        ),
        Exception(
            label: "Charging stop", type: .contrast,
            reason:
                "Section title in the primary token on the sheet background, 17:1. The audit samples the sheet's glass edge."
        ),
        Exception(label: "Done", type: .dynamicType, reason: barButton),
        Exception(label: "Cancel", type: .dynamicType, reason: barButton),
        Exception(label: "Save", type: .dynamicType, reason: barButton),
    ]

    @MainActor static func ignores(_ issue: XCUIAccessibilityAuditIssue) -> Bool {
        guard let element = issue.element else { return true }
        if element.elementType == .map { return true }
        if element.debugDescription.contains("MKAttributionLabel") { return true }
        if issue.auditType == .dynamicType, element.elementType == .staticText { return true }
        return list.contains { $0.label == element.label && $0.type == issue.auditType }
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

    @MainActor private func audit(_ app: XCUIApplication) throws {
        try app.performAccessibilityAudit(for: .all) { issue in
            if AuditExceptions.ignores(issue) { return true }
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
        try audit(app)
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
        try audit(app)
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
        try audit(app)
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
        try audit(app)
        madrid.tap()
        XCTAssertTrue(app.element(containing: "Charging stop needed").waitForExistence(timeout: 5))
        try audit(app)
    }

    @MainActor func testSettings() throws {
        let app = launched()
        XCTAssertTrue(app.openSettings())
        try audit(app)
    }
}
