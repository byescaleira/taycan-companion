import Foundation
import Synchronization

public final class MockBFF: Sendable {
    public static let host = "bff.taycancompanion.invalid"
    public let baseURL: URL
    public let latencies: NetworkScenario.Latencies
    private let state: Mutex<NetworkScenario>
    private let now: @Sendable () -> Date

    public init(
        scenario: NetworkScenario = .normal, latencies: NetworkScenario.Latencies = .standard,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        state = Mutex(scenario)
        self.latencies = latencies
        self.now = now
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
        guard request.httpMethod ?? "GET" == "GET" else {
            return .success(reply(url, 405, ["error": "method_not_allowed"]))
        }
        return .success(route(url))
    }

    private func route(_ url: URL) -> (HTTPURLResponse, Data) {
        let path = url.path.split(separator: "/").map(String.init)
        guard path.starts(with: ["api", "v1", "vehicles"]) else {
            return reply(url, 404, ["error": "not_found"])
        }
        let rest = Array(path.dropFirst(3))
        if rest.isEmpty {
            return fixture("vehicles", url) ?? reply(url, 404, ["error": "not_found"])
        }
        if rest.count == 2, rest[1] == "status" {
            return status(rest[0], url) ?? reply(url, 404, ["error": "unknown_vehicle"])
        }
        return reply(url, 404, ["error": "not_found"])
    }

    private func status(_ id: String, _ url: URL) -> (HTTPURLResponse, Data)? {
        guard let data = Self.fixtureData("\(id)-status"),
            var object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }
        object["read_at"] = ISO8601DateFormatter().string(from: now())
        guard let body = try? JSONSerialization.data(withJSONObject: object) else { return nil }
        return (response(url, 200), body)
    }

    private func fixture(_ name: String, _ url: URL) -> (HTTPURLResponse, Data)? {
        Self.fixtureData(name).map { (response(url, 200), $0) }
    }

    private func reply(_ url: URL, _ code: Int, _ body: [String: String]) -> (HTTPURLResponse, Data)
    {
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
}
