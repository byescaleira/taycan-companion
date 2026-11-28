import Foundation
import TaycanCompanionData
import TaycanCompanionDomain
import Testing

struct VehicleSnapshotCacheTests {
    private func folder() -> URL {
        FileManager.default.temporaryDirectory
            .appending(path: "VehicleSnapshotCacheTests-\(UUID().uuidString)")
    }

    private func status(_ id: String, percent: Int) -> VehicleStatus {
        VehicleStatus(
            vehicleID: VehicleID(id), readAt: Date(timeIntervalSince1970: 1_795_870_000),
            charge: StateOfCharge(percent: percent),
            estimatedRange: Measurement(value: 452, unit: .kilometers), plug: .charging,
            lock: .locked,
            cabin: CabinState(
                temperature: Measurement(value: 21, unit: .celsius), isClimateOn: true),
            odometer: Measurement(value: 12_480, unit: .kilometers),
            tires: TirePressures(
                frontLeft: Measurement(value: 2.6, unit: .bars), frontRight: nil,
                rearLeft: Measurement(value: 2.5, unit: .bars), rearRight: nil))
    }

    @Test func savesAndReadsTheLastReadingPerVehicle() async throws {
        let cache = VehicleSnapshotCache(folder: folder())
        try await cache.save(status("taycan-4s", percent: 78))
        try await cache.save(status("macan-4-electric", percent: 18))
        try await cache.save(status("taycan-4s", percent: 80))
        #expect(await cache.status(for: VehicleID("taycan-4s")) == status("taycan-4s", percent: 80))
        #expect(await cache.status(for: VehicleID("macan-4-electric"))?.charge.percent == 18)
    }

    @Test func nothingSavedReadsAsNil() async {
        #expect(
            await VehicleSnapshotCache(folder: folder()).status(for: VehicleID("taycan-4s")) == nil)
    }

    @Test func aCorruptFileReadsAsNil() async throws {
        let folder = folder()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: folder.appending(path: "vehicle-taycan-4s.json"))
        #expect(
            await VehicleSnapshotCache(folder: folder).status(for: VehicleID("taycan-4s")) == nil)
    }
}
