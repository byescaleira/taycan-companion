import FeatureCore
import SwiftUI
import TaycanCompanionDomain
import Testing

@testable import FeatureMap

@MainActor
@Suite(.enabled(if: SnapshotDevice.shouldRun, Comment(rawValue: SnapshotDevice.reason)))
struct MapSnapshotTests {
    private func listed(_ scene: SnapshotScene, repository: (any ChargerRepository)? = nil) async
        -> MapModel
    {
        let model = scene.mapModel(repository: repository)
        await model.load()
        model.layout = .list
        return model
    }

    @Test func mapList() async {
        let scene = SnapshotScene()
        assertScreen(
            MapScreen().environment(await listed(scene)), in: scene,
            variants: SnapshotVariant.content)
    }

    @Test func mapFilterEmpty() async {
        let scene = SnapshotScene()
        let model = await listed(scene, repository: ACOnlyChargerRepository(base: scene.chargers))
        model.filter = .fastDC
        assertScreen(MapScreen().environment(model), in: scene)
    }

    @Test func mapLoading() {
        let scene = SnapshotScene(scenario: .slow)
        let model = scene.mapModel()
        model.layout = .list
        assertScreen(MapScreen().environment(model), in: scene, wait: 0)
    }

    @Test func mapError() async {
        let scene = SnapshotScene(scenario: .serverError)
        assertScreen(MapScreen().environment(await listed(scene)), in: scene)
    }

    @Test func mapOffline() async {
        let scene = SnapshotScene()
        _ = await listed(scene)
        scene.goOffline()
        assertScreen(MapScreen().environment(await listed(scene)), in: scene)
    }

    @Test func mapChargerSheet() async {
        let scene = SnapshotScene()
        assertScreen(
            ChargerSheet(id: ChargerID("diagonal-mar-fast")).environment(await listed(scene)),
            in: scene,
            variants: [.light, .ax3], isSheet: true)
    }

    @Test func mapDestinations() async {
        let scene = SnapshotScene()
        let model = await listed(scene)
        model.openReach()
        assertScreen(ReachSheet().environment(model), in: scene, isSheet: true)
    }

    @Test func mapReachMadrid() async {
        let scene = SnapshotScene()
        assertScreen(
            ReachResultView(id: DestinationID("madrid")).environment(await listed(scene)),
            in: scene, variants: [.light, .ax3])
    }

    @Test func mapReachValencia() async {
        let scene = SnapshotScene()
        assertScreen(
            ReachResultView(id: DestinationID("valencia")).environment(await listed(scene)),
            in: scene)
    }
}
