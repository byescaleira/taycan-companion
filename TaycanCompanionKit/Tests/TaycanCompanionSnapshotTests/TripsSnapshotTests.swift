import FeatureCore
import FeatureTrips
import SwiftUI
import TaycanCompanionDomain
import Testing

@MainActor
@Suite(.enabled(if: SnapshotDevice.shouldRun, Comment(rawValue: SnapshotDevice.reason)))
struct TripsSnapshotTests {
    private func loaded(
        _ scene: SnapshotScene, _ id: VehicleID = SnapshotScene.taycan,
        repository: (any TripRepository)? = nil
    ) async -> TripsModel {
        let model = scene.tripsModel(id, repository: repository)
        await model.load()
        return model
    }

    @Test func tripsContent() async {
        let scene = SnapshotScene()
        assertScreen(
            TripsScreen().environment(await loaded(scene)), in: scene,
            variants: SnapshotVariant.content)
    }

    @Test func tripsPartial() async {
        let scene = SnapshotScene()
        assertScreen(TripsScreen().environment(await loaded(scene, SnapshotScene.macan)), in: scene)
    }

    @Test func tripsEmpty() async {
        let scene = SnapshotScene()
        let empty = EmptyTripRepository(readAt: SnapshotScene.reading)
        assertScreen(TripsScreen().environment(await loaded(scene, repository: empty)), in: scene)
    }

    @Test func tripsLoading() {
        let scene = SnapshotScene(scenario: .slow)
        assertScreen(TripsScreen().environment(scene.tripsModel()), in: scene, wait: 0)
    }

    @Test func tripsError() async {
        let scene = SnapshotScene(scenario: .serverError)
        assertScreen(TripsScreen().environment(await loaded(scene)), in: scene)
    }

    @Test func tripsOffline() async {
        let scene = SnapshotScene()
        _ = await loaded(scene)
        scene.goOffline()
        assertScreen(TripsScreen().environment(await loaded(scene)), in: scene)
    }

    @Test func tripsDetail() async throws {
        let scene = SnapshotScene()
        let reading = try await scene.trips.trips(for: SnapshotScene.taycan)
        let trip = try #require(reading.trips.max { $0.startedAt < $1.startedAt })
        assertScreen(TripDetailScreen(trip: trip, cachedAt: nil), in: scene)
    }
}
