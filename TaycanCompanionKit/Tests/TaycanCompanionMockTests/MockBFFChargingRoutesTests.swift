import Foundation
import Testing

@testable import TaycanCompanionMock

struct MockBFFChargingRoutesTests {
    private func call(
        _ bff: MockBFF, _ method: String, _ path: String, body: [String: Any]? = nil
    ) async throws -> (Int, [String: Any]) {
        var request = URLRequest(url: bff.baseURL.appending(path: path))
        request.httpMethod = method
        if let body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        let (data, response) = try await bff.session().data(for: request)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        let object = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        return (code, object)
    }

    @Test func readsTheChargingSession() async throws {
        let bff = MockBFF(latencies: .instant)
        let (code, object) = try await call(bff, "GET", "vehicles/taycan-4s/charging")
        #expect(code == 200)
        #expect(object["phase"] as? String == "idle")
        #expect(object["charger"] as? String == "home_ac")
        #expect(object["limit_percent"] as? Int == 80)
    }

    @Test func startsAndStopsTheCharge() async throws {
        let bff = MockBFF(latencies: .instant)
        let (started, startBody) = try await call(bff, "POST", "vehicles/taycan-4s/charging/start")
        #expect(started == 200)
        #expect(startBody["phase"] as? String == "charging")
        #expect(startBody["power_kw"] as? Double == 11)
        let (_, status) = try await call(bff, "GET", "vehicles/taycan-4s/status")
        #expect(status["plug_state"] as? String == "charging")
        #expect(status["charging_ends_at"] is String)
        let (stopped, stopBody) = try await call(bff, "POST", "vehicles/taycan-4s/charging/stop")
        #expect(stopped == 200)
        #expect(stopBody["phase"] as? String == "idle")
    }

    @Test func unpluggedStartIsAConflict() async throws {
        let bff = MockBFF(latencies: .instant)
        let (code, object) = try await call(bff, "POST", "vehicles/macan-4-electric/charging/start")
        #expect(code == 409)
        #expect(object["error"] as? String == "not_plugged_in")
    }

    @Test func savesTheScheduleAndLimit() async throws {
        let bff = MockBFF(latencies: .instant)
        let body: [String: Any] = [
            "limit_percent": 90, "departure": ["hour": 7, "minute": 30, "enabled": true],
        ]
        let (code, object) = try await call(
            bff, "PUT", "vehicles/taycan-4s/charging/settings", body: body)
        #expect(code == 200)
        #expect(object["limit_percent"] as? Int == 90)
        #expect((object["departure"] as? [String: Any])?["hour"] as? Int == 7)
    }

    @Test func invalidLimitIsUnprocessable() async throws {
        let bff = MockBFF(latencies: .instant)
        let (code, object) = try await call(
            bff, "PUT", "vehicles/taycan-4s/charging/settings", body: ["limit_percent": 42])
        #expect(code == 422)
        #expect(object["error"] as? String == "invalid_limit")
    }

    @Test func wrongMethodIsNotAllowed() async throws {
        let bff = MockBFF(latencies: .instant)
        let (code, _) = try await call(bff, "GET", "vehicles/taycan-4s/charging/start")
        #expect(code == 405)
    }

    @Test func serverErrorAppliesToCommands() async throws {
        let bff = MockBFF(scenario: .serverError, latencies: .instant)
        let (code, _) = try await call(bff, "POST", "vehicles/taycan-4s/charging/start")
        #expect(code == 500)
    }
}
