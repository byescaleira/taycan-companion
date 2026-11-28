import Foundation
import Testing

@testable import TaycanCompanionMock

struct MockBFFProtocolTests {
    private func get(_ bff: MockBFF, _ path: String, timeout: TimeInterval = 10) async throws
        -> (Int, [String: Any])
    {
        var request = URLRequest(url: bff.baseURL.appending(path: path))
        request.timeoutInterval = timeout
        let (data, response) = try await bff.session().data(for: request)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        let object = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        return (code, object)
    }

    @Test func listsTheTwoSampleVehicles() async throws {
        let bff = MockBFF(latencies: .instant)
        let (code, object) = try await get(bff, "vehicles")
        let ids = (object["vehicles"] as? [[String: Any]])?.compactMap { $0["id"] as? String }
        #expect(code == 200)
        #expect(ids == ["taycan-4s", "macan-4-electric"])
    }

    @Test func statusIsStampedWithTheRequestTime() async throws {
        let now = Date(timeIntervalSince1970: 1_795_870_000)
        let bff = MockBFF(latencies: .instant, now: { now })
        let (code, object) = try await get(bff, "vehicles/taycan-4s/status")
        #expect(code == 200)
        #expect(object["state_of_charge_percent"] as? Int == 78)
        #expect(object["read_at"] as? String == ISO8601DateFormatter().string(from: now))
    }

    @Test func unknownVehicleIsNotFound() async throws {
        let (code, object) = try await get(MockBFF(latencies: .instant), "vehicles/911/status")
        #expect(code == 404)
        #expect(object["error"] as? String == "unknown_vehicle")
    }

    @Test func serverErrorScenarioAnswers500() async throws {
        let bff = MockBFF(scenario: .serverError, latencies: .instant)
        let (code, _) = try await get(bff, "vehicles")
        #expect(code == 500)
    }

    @Test func offlineScenarioFailsAsNotConnected() async {
        let bff = MockBFF(scenario: .offline, latencies: .instant)
        let error = await #expect(throws: URLError.self) { try await get(bff, "vehicles") }
        #expect(error?.code == .notConnectedToInternet)
    }

    @Test func latencyAboveTheTimeoutFailsAsTimedOut() async {
        let bff = MockBFF(
            scenario: .slow, latencies: NetworkScenario.Latencies(normal: .zero, slow: .seconds(5)))
        let error = await #expect(throws: URLError.self) {
            try await get(bff, "vehicles", timeout: 0.2)
        }
        #expect(error?.code == .timedOut)
    }

    @Test func scenarioChangesApplyToTheNextRequest() async throws {
        let bff = MockBFF(latencies: .instant)
        bff.scenario = .serverError
        #expect(try await get(bff, "vehicles").0 == 500)
        bff.scenario = .normal
        #expect(try await get(bff, "vehicles").0 == 200)
    }

    @Test func eachInstanceKeepsItsOwnScenario() {
        let first = MockBFF(scenario: .offline)
        let second = MockBFF()
        #expect(first.scenario == .offline)
        #expect(second.scenario == .normal)
        #expect(first.baseURL != second.baseURL)
    }
}
