import Foundation
import TaycanCompanionDomain
import Testing

@testable import FeatureCore

@MainActor
struct NavigationTests {
    let sample = Route.trip(
        Trip(
            id: TripID("taycan-1"), vehicleID: VehicleID("taycan-4s"), origin: "Home",
            destination: "Office", startedAt: .distantPast, endedAt: .distantPast,
            distance: Measurement(value: 18.4, unit: .kilometers), energyKWh: 3.9, startPercent: 82,
            endPercent: 78), cachedAt: nil)

    @Test func pushesInCompactWidth() {
        let navigation = TaycanCompanionNavigation()
        navigation.open(sample, in: .vehicle, beside: false)
        #expect(navigation.paths[.vehicle] == [sample])
        navigation.close(in: .vehicle, inspecting: false)
        #expect(navigation.paths[.vehicle]?.isEmpty == true)
    }

    @Test func opensBesideInRegularWidthAndStacksInside() {
        let navigation = TaycanCompanionNavigation()
        navigation.open(sample, in: .vehicle, beside: true)
        #expect(navigation.inspector?.route == sample)
        navigation.open(sample, in: .vehicle, beside: true)
        #expect(navigation.inspectorPath == [sample])
        navigation.close(in: .vehicle, inspecting: true)
        navigation.close(in: .vehicle, inspecting: true)
        #expect(navigation.inspector == nil)
    }

    @Test func switchingTabsClosesTheInspectorOfAnotherTab() {
        let navigation = TaycanCompanionNavigation()
        navigation.open(sample, in: .vehicle, beside: true)
        navigation.selectedSection = .settings
        navigation.closeInspectorOutsideSelection()
        #expect(navigation.inspector == nil)
    }

    @Test func reachOpensTheMapOnce() {
        let navigation = TaycanCompanionNavigation()
        navigation.openReach()
        #expect(navigation.selectedSection == .map)
        #expect(navigation.consumeReach())
        #expect(!navigation.consumeReach())
    }

    @Test func sectionsKeepTheTabOrder() {
        #expect(AppSection.allCases == [.vehicle, .charging, .trips, .map, .settings])
        #expect(AppSection.trips.systemImage == "road.lanes")
        #expect(AppSection.map.systemImage == "map")
    }
}
