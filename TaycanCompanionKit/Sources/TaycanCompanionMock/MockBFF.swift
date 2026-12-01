import Foundation
import Synchronization
import TaycanCompanionDomain

public final class MockBFF: Sendable {
    public static let host = "bff.taycancompanion.invalid"
    public let baseURL: URL
    public let latencies: NetworkScenario.Latencies
    public let charging: ChargingSimulator
    private let state: Mutex<NetworkScenario>
    let now: @Sendable () -> Date
    let calendar: Calendar

    public init(
        scenario: NetworkScenario = .normal, latencies: NetworkScenario.Latencies = .standard,
        charging: ChargingSimulator = ChargingSimulator(),
        now: @escaping @Sendable () -> Date = { Date() }, calendar: Calendar = .autoupdatingCurrent
    ) {
        state = Mutex(scenario)
        self.latencies = latencies
        self.charging = charging
        self.now = now
        self.calendar = calendar
        let id = UUID().uuidString.lowercased()
        var components = URLComponents()
        components.scheme = "https"
        components.host = "\(id).\(Self.host)"
        components.path = "/api/v1"
        baseURL = components.url ?? URL(filePath: "/")
        MockBFFProtocol.register(self, for: id)
    }

    public var scenario: NetworkScenario {
        get { state.withLock { $0 } }
        set { state.withLock { $0 = newValue } }
    }

    public func setCharger(_ charger: ChargerKind, for id: VehicleID) async {
        await charging.setCharger(charger, for: id, at: now())
    }

    public func setSpeed(_ speed: ChargingSpeed) async {
        await charging.setSpeed(speed, at: now())
    }

    public func session() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockBFFProtocol.self]
        configuration.timeoutIntervalForRequest = 10
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: configuration)
    }

    func respond(to request: URLRequest) async -> Result<(HTTPURLResponse, Data), URLError> {
        let scenario = scenario
        if scenario == .offline { return .failure(URLError(.notConnectedToInternet)) }
        let latency = latencies.latency(for: scenario)
        let timeout = Duration.seconds(request.timeoutInterval)
        do {
            if latency > timeout {
                try await Task.sleep(for: timeout)
                return .failure(URLError(.timedOut))
            }
            try await Task.sleep(for: latency)
        } catch {
            return .failure(URLError(.cancelled))
        }
        guard let url = request.url else { return .failure(URLError(.badURL)) }
        if scenario == .serverError { return .success(reply(url, 500, ["error": "internal"])) }
        return .success(await route(request, url))
    }

    private func route(_ request: URLRequest, _ url: URL) async -> (HTTPURLResponse, Data) {
        let method = request.httpMethod ?? "GET"
        let path = url.path.split(separator: "/").map(String.init)
        if path == ["api", "v1", "chargers"] || path == ["api", "v1", "destinations"] {
            return place(path[2], method: method, url: url)
        }
        guard path.starts(with: ["api", "v1", "vehicles"]) else {
            return reply(url, 404, ["error": "not_found"])
        }
        let rest = Array(path.dropFirst(3))
        switch (method, rest.count) {
        case ("GET", 0):
            return fixture("vehicles", url) ?? reply(url, 404, ["error": "not_found"])
        case (_, 2) where rest[1] == "trips":
            guard method == "GET" else { return reply(url, 405, ["error": "method_not_allowed"]) }
            return trips(rest[0], url) ?? reply(url, 404, ["error": "unknown_vehicle"])
        case ("GET", 2) where rest[1] == "status":
            return await status(rest[0], url) ?? reply(url, 404, ["error": "unknown_vehicle"])
        case (_, 2...3) where rest[1] == "charging":
            return await charging(
                VehicleID(rest[0]), action: rest.count == 3 ? rest[2] : nil, method: method,
                body: Self.body(of: request), url: url)
        case ("GET", _):
            return reply(url, 404, ["error": "not_found"])
        default:
            return reply(url, 405, ["error": "method_not_allowed"])
        }
    }

    private func status(_ id: String, _ url: URL) async -> (HTTPURLResponse, Data)? {
        guard let data = Self.fixtureData("\(id)-status"),
            var object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }
        let time = now()
        object["read_at"] = ISO8601DateFormatter().string(from: time)
        if let live = await charging.reading(for: VehicleID(id), at: time) {
            if let range = Self.range(object, percent: live.percent) {
                object["estimated_range_km"] = range
            }
            object["state_of_charge_percent"] = live.percent
            object["plug_state"] =
                switch live.plug {
                case .unplugged: "unplugged"
                case .pluggedIn: "plugged_in"
                case .charging: "charging"
                }
            if let endsAt = live.endsAt {
                object["charging_ends_at"] = ISO8601DateFormatter().string(from: endsAt)
            }
        }
        guard let body = try? JSONSerialization.data(withJSONObject: object) else { return nil }
        return (response(url, 200), body)
    }

    private func fixture(_ name: String, _ url: URL) -> (HTTPURLResponse, Data)? {
        Self.fixtureData(name).map { (response(url, 200), $0) }
    }

    func reply(_ url: URL, _ code: Int, _ body: [String: Any]) -> (HTTPURLResponse, Data) {
        (response(url, code), (try? JSONSerialization.data(withJSONObject: body)) ?? Data())
    }

    private func response(_ url: URL, _ code: Int) -> HTTPURLResponse {
        HTTPURLResponse(
            url: url, statusCode: code, httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "application/json"]) ?? HTTPURLResponse()
    }

    static func fixtureData(_ name: String) -> Data? {
        Bundle.module.url(forResource: name, withExtension: "json", subdirectory: "Fixtures")
            .flatMap { try? Data(contentsOf: $0) }
    }

    static func body(of request: URLRequest) -> Data? {
        if let body = request.httpBody { return body }
        guard let stream = request.httpBodyStream else { return nil }
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 4096)
        while stream.hasBytesAvailable {
            let count = stream.read(&buffer, maxLength: buffer.count)
            guard count > 0 else { break }
            data.append(buffer, count: count)
        }
        return data
    }
}
