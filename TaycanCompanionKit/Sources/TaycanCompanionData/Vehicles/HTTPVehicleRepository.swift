import Foundation
import TaycanCompanionDomain

public struct HTTPVehicleRepository: VehicleRepository {
    private let baseURL: URL
    private let session: URLSession
    private let cache: VehicleSnapshotCache

    public init(baseURL: URL, session: URLSession, cache: VehicleSnapshotCache) {
        self.baseURL = baseURL
        self.session = session
        self.cache = cache
    }

    public func vehicles() async throws -> [Vehicle] {
        do {
            let list: VehicleListDTO = try await get("vehicles")
            let vehicles = list.vehicles.map(\.vehicle)
            try? await cache.save(vehicles)
            return vehicles
        } catch TaycanCompanionError.offline {
            guard let cached = await cache.vehicles() else { throw TaycanCompanionError.offline }
            return cached
        }
    }

    public func status(for id: VehicleID) async throws -> VehicleReading {
        do {
            let dto: VehicleStatusDTO = try await get("vehicles/\(id.rawValue)/status")
            let status = dto.status
            try? await cache.save(status)
            return VehicleReading(status: status, isFromCache: false)
        } catch TaycanCompanionError.offline {
            guard let cached = await cache.status(for: id) else {
                throw TaycanCompanionError.offline
            }
            return VehicleReading(status: cached, isFromCache: true)
        }
    }

    private func get<Value: Decodable>(_ path: String) async throws -> Value {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: baseURL.appending(path: path))
        } catch let error as URLError {
            throw Self.map(error)
        }
        guard let http = response as? HTTPURLResponse else { throw TaycanCompanionError.decoding }
        guard (200..<300).contains(http.statusCode) else {
            throw TaycanCompanionError.server(statusCode: http.statusCode)
        }
        do {
            return try VehicleJSON.decoder().decode(Value.self, from: data)
        } catch {
            throw TaycanCompanionError.decoding
        }
    }

    static func map(_ error: URLError) -> any Error {
        switch error.code {
        case .cancelled: CancellationError()
        case .timedOut: TaycanCompanionError.timeout
        case .notConnectedToInternet, .networkConnectionLost, .cannotConnectToHost,
            .cannotFindHost, .dataNotAllowed:
            TaycanCompanionError.offline
        default: TaycanCompanionError.unexpected
        }
    }
}
