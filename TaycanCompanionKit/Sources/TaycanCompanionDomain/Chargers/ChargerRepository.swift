import Foundation

public protocol ChargerRepository: Sendable {
    func chargerMap() async throws -> ChargerMap
}
