import Foundation
import TaycanCompanionDomain
import Testing

@testable import TaycanCompanionMock

enum MockCall {
    static func json(_ bff: MockBFF, _ path: String, method: String = "GET") async throws -> (
        Int, [String: Any]
    ) {
        var request = URLRequest(url: bff.baseURL.appending(path: path))
        request.httpMethod = method
        let (data, response) = try await bff.session().data(for: request)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        let object = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        return (code, object)
    }

    static let now = Date(timeIntervalSince1970: 1_796_032_800)

    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Madrid") ?? .gmt
        return calendar
    }()

    static func bff(now: Date = now) -> MockBFF {
        MockBFF(latencies: .instant, now: { now }, calendar: calendar)
    }
}

struct MockBFFPlacesRoutesTests {
    @Test func servesTheThirteenSampleChargers() async throws {
        let (code, object) = try await MockCall.json(MockCall.bff(), "chargers")
        let chargers = try #require(object["chargers"] as? [[String: Any]])
        #expect(code == 200)
        #expect(chargers.count == 13)
        #expect(chargers.filter { $0["kind"] as? String == "fast_dc" }.count == 10)
        #expect(object["read_at"] is String)
        let badalona = chargers.first { $0["id"] as? String == "badalona-retail-park" }
        #expect(badalona?["free_spots"] == nil)
    }

    @Test func servesTheSevenSampleDestinations() async throws {
        let (code, object) = try await MockCall.json(MockCall.bff(), "destinations")
        let destinations = try #require(object["destinations"] as? [[String: Any]])
        #expect(code == 200)
        #expect(destinations.count == 7)
        let madrid = destinations.first { $0["id"] as? String == "madrid" }
        #expect((madrid?["stops"] as? [[String: Any]])?.count == 3)
    }

    @Test func tripsHaveDatesBeforeTheReading() async throws {
        let (code, object) = try await MockCall.json(MockCall.bff(), "vehicles/taycan-4s/trips")
        let trips = try #require(object["trips"] as? [[String: Any]])
        #expect(code == 200)
        #expect(trips.count == 8)
        let formatter = ISO8601DateFormatter()
        for trip in trips {
            let start = try #require(
                (trip["started_at"] as? String).flatMap { formatter.date(from: $0) })
            let end = try #require(
                (trip["ended_at"] as? String).flatMap { formatter.date(from: $0) })
            #expect(start < end && end <= MockCall.now)
            #expect(MockCall.now.timeIntervalSince(start) < 30 * 86_400)
            #expect(trip["days_ago"] == nil)
        }
        let first = try #require(
            (trips.first?["started_at"] as? String).flatMap { formatter.date(from: $0) })
        let parts = MockCall.calendar.dateComponents([.hour, .minute], from: first)
        #expect(parts.hour == 8 && parts.minute == 10)
        #expect(MockCall.calendar.isDate(first, inSameDayAs: MockCall.now))
    }

    @Test func tripLaterThanTheReadingMovesToTheDayBefore() {
        let bff = MockCall.bff()
        let trip: [String: Any] = ["days_ago": 0, "start_time": "23:30", "duration_minutes": 20]
        let dates = bff.dates(of: trip, before: MockCall.now)
        #expect(dates.map { $0.1 <= MockCall.now } == true)
    }

    @Test func unknownCarAndOtherMethodsFail() async throws {
        let bff = MockCall.bff()
        let (unknown, _) = try await MockCall.json(bff, "vehicles/unknown/trips")
        let (post, _) = try await MockCall.json(bff, "chargers", method: "POST")
        let (put, _) = try await MockCall.json(bff, "vehicles/taycan-4s/trips", method: "PUT")
        #expect(unknown == 404)
        #expect(post == 405)
        #expect(put == 405)
    }

    @Test func serverErrorScenarioAppliesToTheNewRoutes() async throws {
        let bff = MockCall.bff()
        bff.scenario = .serverError
        let (code, _) = try await MockCall.json(bff, "destinations")
        #expect(code == 500)
    }

    @Test func statusCarriesTheCarLocation() async throws {
        let (_, object) = try await MockCall.json(MockCall.bff(), "vehicles/taycan-4s/status")
        let location = try #require(object["location"] as? [String: Any])
        #expect(location["name"] as? String == "Home · Eixample")
        #expect(location["latitude"] as? Double == 41.3917)
    }
}

struct MockBFFRangeTests {
    @Test func rangeFollowsTheSimulatedCharge() async throws {
        let simulator = ChargingSimulator()
        _ = try await simulator.start(VehicleID("taycan-4s"), at: MockCall.now)
        let later = MockCall.now.addingTimeInterval(20 * 60)
        let bff = MockBFF(latencies: .instant, charging: simulator, now: { later })
        let (_, object) = try await MockCall.json(bff, "vehicles/taycan-4s/status")
        #expect(object["state_of_charge_percent"] as? Int == 80)
        #expect(object["estimated_range_km"] as? Int == 464)
    }

    @Test func rangeMatchesTheFixtureOnFirstOpening() async throws {
        let (_, taycan) = try await MockCall.json(MockCall.bff(), "vehicles/taycan-4s/status")
        let (_, macan) = try await MockCall.json(MockCall.bff(), "vehicles/macan-4-electric/status")
        #expect(taycan["estimated_range_km"] as? Int == 452)
        #expect(macan["estimated_range_km"] as? Int == 98)
    }
}

struct TripFixturesTests {
    func trips(_ id: String) throws -> [[String: Any]] {
        let data = try #require(MockBFF.fixtureData("\(id)-trips"))
        let object = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        return try #require(object?["trips"] as? [[String: Any]])
    }

    @Test(arguments: [("taycan-4s", 97.0), ("macan-4-electric", 95.0)])
    func percentagesMatchTheEnergy(id: String, usable: Double) throws {
        for trip in try trips(id) {
            guard let energy = trip["energy_kwh"] as? Double else { continue }
            let start = try #require(trip["start_percent"] as? Int)
            let end = try #require(trip["end_percent"] as? Int)
            #expect(abs(Double(start - end) - energy / usable * 100) <= 1)
            #expect(try #require(trip["days_ago"] as? Int) < 30)
        }
    }

    @Test(arguments: ["taycan-4s", "macan-4-electric"])
    func odometerCoversTheTrips(id: String) throws {
        let status = try #require(MockBFF.fixtureData("\(id)-status"))
        let object = try JSONSerialization.jsonObject(with: status) as? [String: Any]
        let odometer = try #require(object?["odometer_km"] as? Double)
        let total = try trips(id).reduce(0.0) { $0 + ($1["distance_km"] as? Double ?? 0) }
        #expect(odometer > total)
    }
}
