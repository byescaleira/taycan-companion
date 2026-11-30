import Foundation
import TaycanCompanionDomain

public struct BFFClient: Sendable {
    struct Failure: Decodable {
        let error: String
        let limitPercent: Int?
    }

    struct Empty: Encodable {}

    private let baseURL: URL
    private let session: URLSession

    public init(baseURL: URL, session: URLSession) {
        self.baseURL = baseURL
        self.session = session
    }

    func get<Value: Decodable>(_ path: String) async throws -> Value {
        try await perform(URLRequest(url: baseURL.appending(path: path)))
    }

    func send<Value: Decodable>(_ method: String, _ path: String) async throws -> Value {
        try await send(method, path, body: Empty?.none)
    }

    func send<Value: Decodable, Body: Encodable>(_ method: String, _ path: String, body: Body?)
        async throws -> Value
    {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = method
        if let body {
            request.httpBody = try VehicleJSON.encoder().encode(body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        return try await perform(request)
    }

    private func perform<Value: Decodable>(_ request: URLRequest) async throws -> Value {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError {
            throw Self.map(error)
        }
        guard let http = response as? HTTPURLResponse else { throw TaycanCompanionError.decoding }
        guard (200..<300).contains(http.statusCode) else {
            throw Self.failure(http.statusCode, data)
        }
        do {
            return try VehicleJSON.decoder().decode(Value.self, from: data)
        } catch {
            throw TaycanCompanionError.decoding
        }
    }

    static func failure(_ statusCode: Int, _ data: Data) -> TaycanCompanionError {
        let failure = try? VehicleJSON.decoder().decode(Failure.self, from: data)
        switch (statusCode, failure?.error) {
        case (409, "not_plugged_in"): return .notPluggedIn
        case (409, "at_limit"):
            return .atLimit(failure?.limitPercent ?? ChargeLimit.default.percent)
        case (422, "invalid_limit"): return .invalidLimit
        default: return .server(statusCode: statusCode)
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
