import Testing

@testable import FeatureCore

@MainActor
struct NavigationTests {
    @Test func pushesInCompactWidth() {
        let navigation = TaycanCompanionNavigation()
        navigation.open(Route(), in: .vehicle, beside: false)
        #expect(navigation.paths[.vehicle] == [Route()])
        navigation.close(in: .vehicle, inspecting: false)
        #expect(navigation.paths[.vehicle]?.isEmpty == true)
    }

    @Test func opensBesideInRegularWidthAndStacksInside() {
        let navigation = TaycanCompanionNavigation()
        navigation.open(Route(), in: .vehicle, beside: true)
        #expect(navigation.inspector?.route == Route())
        navigation.open(Route(), in: .vehicle, beside: true)
        #expect(navigation.inspectorPath == [Route()])
        navigation.close(in: .vehicle, inspecting: true)
        navigation.close(in: .vehicle, inspecting: true)
        #expect(navigation.inspector == nil)
    }

    @Test func switchingTabsClosesTheInspectorOfAnotherTab() {
        let navigation = TaycanCompanionNavigation()
        navigation.open(Route(), in: .vehicle, beside: true)
        navigation.selectedSection = .settings
        navigation.closeInspectorOutsideSelection()
        #expect(navigation.inspector == nil)
    }
}
