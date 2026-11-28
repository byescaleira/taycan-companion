import Foundation
import Observation
import TaycanCompanionData

@MainActor @Observable
public final class TaycanCompanionServices {
    public static let shared = TaycanCompanionServices()
    public var pendingURL: URL?
    @ObservationIgnored private var opening: Task<TaycanCompanionDatabase, any Error>?

    private init() {}

    public func database(cloudSync: Bool) async throws -> TaycanCompanionDatabase {
        if let opening {
            do { return try await opening.value } catch { self.opening = nil }
        }
        let task = Task.detached(priority: .userInitiated) {
            try TaycanCompanionDatabase.open(cloudSync: cloudSync)
        }
        opening = task
        do {
            return try await task.value
        } catch {
            opening = nil
            throw error
        }
    }

    public static var launchCloudSync: Bool {
        #if targetEnvironment(simulator)
            false
        #else
            true
        #endif
    }
}
