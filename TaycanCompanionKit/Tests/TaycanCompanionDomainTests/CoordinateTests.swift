import Foundation
import TaycanCompanionDomain
import Testing

enum SamplePlaces {
    static let home = Coordinate(latitude: 41.3917, longitude: 2.1649)
    static let readAt = Date(timeIntervalSince1970: 1_796_032_800)

    static func charger(
        _ id: String, _ latitude: Double, _ longitude: Double, kind: PublicChargerKind = .fastDC,
        power: Double = 300, free: Int? = 2
    ) -> PublicCharger {
        PublicCharger(
            id: ChargerID(id), name: id,
            coordinate: Coordinate(latitude: latitude, longitude: longitude),
            kind: kind, powerKW: power, connectors: ["CCS2"], freeSpots: free, totalSpots: 4,
            readAt: readAt)
    }

    static let glories = charger("Glòries Fast Hub", 41.4036, 2.1874)
    static let portVell = charger("Port Vell Parking", 41.3770, 2.1830, kind: .ac, power: 22)
    static let sants = charger("Sants Station", 41.3791, 2.1402, kind: .ac, power: 22)
    static let diagonalMar = charger("Diagonal Mar Fast", 41.4108, 2.2163, power: 150)
    static let lleida = charger("lleida", 41.6040, 0.6100, power: 350)
    static let zaragoza = charger("zaragoza", 41.6560, -0.8770, power: 300)
    static let medinaceli = charger("medinaceli", 41.1700, -2.4330, power: 150)
    static let macanet = charger("macanet", 41.7740, 2.7480, power: 150)

    static func km(_ value: Double) -> Measurement<UnitLength> {
        Measurement(value: value, unit: .kilometers)
    }

    static func destination(
        _ name: String, _ kilometers: Double, stops: [(PublicCharger, Double)] = []
    )
        -> Destination
    {
        Destination(
            id: DestinationID(name), name: name, coordinate: home, roadDistance: km(kilometers),
            stops: stops.map { RouteCharger(chargerID: $0.0.id, distanceFromStart: km($0.1)) })
    }
}

struct CoordinateTests {
    @Test func homeToGloriesIsAboutTwoPointThreeKilometers() {
        let distance = SamplePlaces.home.distance(to: SamplePlaces.glories.coordinate).value
        #expect(distance >= 2.2 && distance <= 2.4)
    }

    @Test func samePointIsZero() {
        #expect(SamplePlaces.home.distance(to: SamplePlaces.home).value == 0)
    }

    @Test func nearestSortsByDistanceAndFilters() {
        let map = ChargerMap(
            chargers: [
                SamplePlaces.diagonalMar, SamplePlaces.sants, SamplePlaces.glories,
                SamplePlaces.portVell,
            ],
            destinations: [], readAt: SamplePlaces.readAt, isFromCache: false)
        #expect(
            map.nearest(to: SamplePlaces.home).map(\.name) == [
                "Port Vell Parking", "Glòries Fast Hub", "Sants Station", "Diagonal Mar Fast",
            ])
        #expect(
            map.nearest(to: SamplePlaces.home, kind: .fastDC).map(\.name) == [
                "Glòries Fast Hub", "Diagonal Mar Fast",
            ])
        #expect(map.nearest(to: SamplePlaces.home, limit: 1).count == 1)
    }
}
