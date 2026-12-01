import FeatureCharging
import FeatureCore
import FeatureMap
import FeatureSettings
import FeatureTrips
import FeatureVehicle
import Foundation
import SnapshotTesting
import SwiftUI
import Synchronization
import TaycanCompanionData
import TaycanCompanionDesignSystem
import TaycanCompanionDomain
import TaycanCompanionMock
import Testing
import UIKit

final class SnapshotClock: Sendable {
    private let value: Mutex<Date>

    init(_ date: Date) { value = Mutex(date) }

    var now: Date { value.withLock { $0 } }

    func advance(by interval: TimeInterval) {
        value.withLock { $0 = $0.addingTimeInterval(interval) }
    }
}

@MainActor
final class SnapshotScene {
    static let timeZone = TimeZone(identifier: "America/New_York") ?? .gmt
    static let locale = Locale(identifier: "en_US@measure=metric")
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        calendar.locale = locale
        return calendar
    }()
    static let reading = date(hour: 9, minute: 55)
    static let screen = date(hour: 10, minute: 0)

    static let taycan = VehicleID("taycan-4s")
    static let macan = VehicleID("macan-4-electric")

    let clock: SnapshotClock
    let bff: MockBFF
    let vehicles: HTTPVehicleRepository
    let charging: HTTPChargingRepository
    let trips: HTTPTripRepository
    let chargers: HTTPChargerRepository
    let defaults: UserDefaults

    init(scenario: NetworkScenario = .normal) {
        NSTimeZone.default = Self.timeZone
        let folder = URL.temporaryDirectory.appending(path: "snapshots-\(UUID().uuidString)")
        let clock = SnapshotClock(Self.reading)
        self.clock = clock
        bff = MockBFF(
            scenario: scenario,
            latencies: NetworkScenario.Latencies(normal: .zero, slow: .seconds(5)),
            charging: ChargingSimulator(
                folder: folder.appending(path: "MockBFF"), calendar: Self.calendar),
            now: { clock.now }, calendar: Self.calendar)
        let client = BFFClient(baseURL: bff.baseURL, session: bff.session())
        let cache = VehicleSnapshotCache(folder: folder.appending(path: "VehicleSnapshots"))
        vehicles = HTTPVehicleRepository(client: client, cache: cache)
        charging = HTTPChargingRepository(client: client, cache: cache)
        trips = HTTPTripRepository(client: client, cache: cache)
        chargers = HTTPChargerRepository(client: client, cache: cache)
        let suite = "snapshots-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite) ?? .standard
    }

    static func date(hour: Int, minute: Int) -> Date {
        calendar.date(
            from: DateComponents(year: 2026, month: 11, day: 30, hour: hour, minute: minute))
            ?? .distantPast
    }

    func vehicleModel(_ id: VehicleID = taycan) -> VehicleModel {
        VehicleModel(
            repository: vehicles, savedSelection: id, remember: { _ in }, locale: { Self.locale })
    }

    func chargingModel(_ id: VehicleID = taycan) -> ChargingModel {
        let clock = clock
        return ChargingModel(
            repository: charging, garage: vehicles, activities: SilentActivities(),
            savedSelection: id, remember: { _ in }, now: { clock.now }, calendar: Self.calendar,
            locale: { Self.locale }, pollInterval: .seconds(3600))
    }

    func tripsModel(_ id: VehicleID = taycan, repository: (any TripRepository)? = nil) -> TripsModel
    {
        let clock = clock
        return TripsModel(
            repository: repository ?? trips, garage: vehicles, savedSelection: id,
            remember: { _ in },
            now: { clock.now }, calendar: Self.calendar, locale: { Self.locale })
    }

    func mapModel(_ id: VehicleID = taycan, repository: (any ChargerRepository)? = nil) -> MapModel
    {
        let clock = clock
        return MapModel(
            repository: repository ?? chargers, garage: vehicles, savedSelection: id,
            remember: { _ in }, now: { clock.now }, calendar: Self.calendar, locale: { Self.locale }
        )
    }

    func settingsModel() -> SettingsModel {
        SettingsModel(
            defaults: defaults,
            info: AppInfo(info: ["CFBundleShortVersionString": "1.0.0", "CFBundleVersion": "1"]))
    }

    func goOffline() { bff.scenario = .offline }

    func failServer() { bff.scenario = .serverError }

    func host<Content: View>(
        _ content: Content, variant: SnapshotVariant, screenDate: Date = SnapshotScene.screen,
        isSheet: Bool = false
    ) -> UIViewController {
        let root = Group {
            if isSheet { content } else { NavigationStack { content } }
        }
        .environment(TaycanCompanionNavigation())
        .environment(\.screenDate, screenDate)
        .environment(\.locale, Self.locale)
        .environment(\.timeZone, Self.timeZone)
        .environment(\.calendar, Self.calendar)
        .environment(\.dynamicTypeSize, variant.dynamicTypeSize)
        .environment(\.colorScheme, variant.colorScheme)
        .environment(\.flatControls, true)
        .environment(\.materialTime, 0)
        .environment(\.materialTilt, .zero)
        .transaction { $0.disablesAnimations = true }
        let controller = UIHostingController(rootView: root)
        controller.overrideUserInterfaceStyle = variant.style
        return controller
    }
}

@MainActor
func assertScreen<Content: View>(
    _ content: Content, in scene: SnapshotScene, variants: [SnapshotVariant] = [.light],
    screenDate: Date = SnapshotScene.screen, isSheet: Bool = false, wait: TimeInterval = 1.3,
    fileID: StaticString = #fileID, filePath: StaticString = #filePath,
    testName: String = #function, line: UInt = #line, column: UInt = #column
) {
    if let folder = SnapshotDevice.previewFolder {
        for variant in variants {
            let controller = scene.host(
                content, variant: variant, screenDate: screenDate, isSheet: isSheet)
            let result = verifySnapshot(
                of: controller,
                as: wait > 0 ? .wait(for: wait, on: variant.strategy) : variant.strategy,
                named: variant.name, record: .all,
                snapshotDirectory:
                    "\(folder)/\(fileID.description.split(separator: "/").last ?? "")",
                fileID: fileID, file: filePath, testName: testName, line: line, column: column)
            print("SNAPSHOT-PREVIEW \(folder) \(result ?? "ok")")
        }
        return
    }
    guard SnapshotDevice.isReference else {
        if SnapshotDevice.isRequired {
            Issue.record(Comment(rawValue: SnapshotDevice.reason))
        }
        return
    }
    for variant in variants {
        let controller = scene.host(
            content, variant: variant, screenDate: screenDate, isSheet: isSheet)
        assertSnapshot(
            of: controller,
            as: wait > 0 ? .wait(for: wait, on: variant.strategy) : variant.strategy,
            named: variant.name, fileID: fileID, file: filePath, testName: testName, line: line,
            column: column)
    }
}
