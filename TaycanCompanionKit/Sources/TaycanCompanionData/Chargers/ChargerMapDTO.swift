import Foundation
import TaycanCompanionDomain

struct ChargerListDTO: Codable, Sendable, Equatable {
    let readAt: Date
    let chargers: [PublicChargerDTO]
}

struct DestinationListDTO: Codable, Sendable, Equatable {
    let readAt: Date
    let destinations: [DestinationDTO]
}

struct ChargerMapDTO: Codable, Sendable, Equatable {
    let readAt: Date
    let chargers: [PublicChargerDTO]
    let destinations: [DestinationDTO]

    func map(isFromCache: Bool) -> ChargerMap {
        ChargerMap(
            chargers: chargers.map { $0.charger(readAt: readAt) },
            destinations: destinations.map(\.destination), readAt: readAt, isFromCache: isFromCache)
    }
}

struct PublicChargerDTO: Codable, Sendable, Equatable {
    enum Kind: String, Codable, Sendable {
        case fastDC = "fast_dc"
        case ac
    }

    let id: String
    let name: String
    let latitude: Double
    let longitude: Double
    let kind: Kind
    let powerKw: Double
    let connectors: [String]
    let freeSpots: Int?
    let totalSpots: Int

    func charger(readAt: Date) -> PublicCharger {
        PublicCharger(
            id: ChargerID(id), name: name,
            coordinate: Coordinate(latitude: latitude, longitude: longitude),
            kind: kind == .fastDC ? .fastDC : .ac, powerKW: powerKw, connectors: connectors,
            freeSpots: freeSpots, totalSpots: totalSpots, readAt: readAt)
    }
}

struct RouteChargerDTO: Codable, Sendable, Equatable {
    let chargerId: String
    let distanceFromStartKm: Double
}

struct DestinationDTO: Codable, Sendable, Equatable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double
    let roadDistanceKm: Double
    let stops: [RouteChargerDTO]

    var destination: Destination {
        Destination(
            id: DestinationID(id), name: name,
            coordinate: Coordinate(latitude: latitude, longitude: longitude),
            roadDistance: Measurement(value: roadDistanceKm, unit: .kilometers),
            stops: stops.map {
                RouteCharger(
                    chargerID: ChargerID($0.chargerId),
                    distanceFromStart: Measurement(value: $0.distanceFromStartKm, unit: .kilometers)
                )
            })
    }
}
