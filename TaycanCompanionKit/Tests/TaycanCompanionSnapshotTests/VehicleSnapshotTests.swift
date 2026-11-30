import FeatureCore
import FeatureVehicle
import SwiftUI
import Testing

@MainActor
@Suite(.enabled(if: SnapshotDevice.shouldRun, Comment(rawValue: SnapshotDevice.reason)))
struct VehicleSnapshotTests {
    @Test func vehicleContent() async {
        let scene = SnapshotScene()
        let model = scene.vehicleModel()
        await model.load()
        assertScreen(
            VehicleScreen().environment(model), in: scene,
            variants: SnapshotVariant.content + [.iPadLight])
    }

    @Test func vehicleStaleReading() async {
        let scene = SnapshotScene()
        let model = scene.vehicleModel()
        await model.load()
        assertScreen(
            VehicleScreen().environment(model), in: scene,
            screenDate: SnapshotScene.reading.addingTimeInterval(3 * 3600))
    }

    @Test func vehicleLoading() {
        let scene = SnapshotScene(scenario: .slow)
        assertScreen(VehicleScreen().environment(scene.vehicleModel()), in: scene, wait: 0)
    }

    @Test func vehicleError() async {
        let scene = SnapshotScene(scenario: .serverError)
        let model = scene.vehicleModel()
        await model.load()
        assertScreen(VehicleScreen().environment(model), in: scene)
    }

    @Test func vehicleOffline() async {
        let scene = SnapshotScene()
        await scene.vehicleModel().load()
        scene.goOffline()
        let model = scene.vehicleModel()
        await model.load()
        assertScreen(VehicleScreen().environment(model), in: scene)
    }
}
