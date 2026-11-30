import FeatureCore
import SwiftUI
import TaycanCompanionDomain
import Testing

@testable import FeatureCharging

@MainActor
@Suite(.enabled(if: SnapshotDevice.shouldRun, Comment(rawValue: SnapshotDevice.reason)))
struct ChargingSnapshotTests {
    private func loaded(_ scene: SnapshotScene, _ id: VehicleID = SnapshotScene.taycan) async
        -> ChargingModel
    {
        let model = scene.chargingModel(id)
        await model.load()
        return model
    }

    @Test func chargingActive() async throws {
        let scene = SnapshotScene()
        _ = try await scene.charging.start(SnapshotScene.taycan)
        assertScreen(
            ChargingScreen().environment(await loaded(scene)), in: scene,
            variants: SnapshotVariant.content)
    }

    @Test func chargingPluggedIn() async throws {
        let scene = SnapshotScene()
        _ = try await scene.charging.save(
            ChargingSettings(departure: .default), for: SnapshotScene.taycan)
        assertScreen(ChargingScreen().environment(await loaded(scene)), in: scene)
    }

    @Test func chargingUnplugged() async {
        let scene = SnapshotScene()
        assertScreen(
            ChargingScreen().environment(await loaded(scene, SnapshotScene.macan)), in: scene)
    }

    @Test func chargingCompleted() async throws {
        let scene = SnapshotScene()
        await scene.bff.setSpeed(.fast)
        _ = try await scene.charging.start(SnapshotScene.taycan)
        scene.clock.advance(by: 2 * 3600)
        assertScreen(ChargingScreen().environment(await loaded(scene)), in: scene)
    }

    @Test func chargingInterrupted() async throws {
        let scene = SnapshotScene()
        _ = try await scene.charging.start(SnapshotScene.taycan)
        scene.clock.advance(by: 600)
        await scene.bff.setCharger(.unplugged, for: SnapshotScene.taycan)
        scene.clock.advance(by: 60)
        assertScreen(ChargingScreen().environment(await loaded(scene)), in: scene)
    }

    @Test func chargingSchedule() async {
        let scene = SnapshotScene()
        assertScreen(
            ChargingScheduleSheet().environment(await loaded(scene)), in: scene, isSheet: true)
    }

    @Test func chargingLoading() {
        let scene = SnapshotScene(scenario: .slow)
        assertScreen(ChargingScreen().environment(scene.chargingModel()), in: scene, wait: 0)
    }

    @Test func chargingError() async {
        let scene = SnapshotScene(scenario: .serverError)
        assertScreen(ChargingScreen().environment(await loaded(scene)), in: scene)
    }

    @Test func chargingOffline() async {
        let scene = SnapshotScene()
        _ = await loaded(scene)
        scene.goOffline()
        assertScreen(ChargingScreen().environment(await loaded(scene)), in: scene)
    }
}
