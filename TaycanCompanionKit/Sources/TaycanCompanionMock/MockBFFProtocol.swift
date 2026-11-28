import Foundation
import Synchronization

public final class MockBFFProtocol: URLProtocol {
    private static let registry = Mutex<[String: MockBFF]>([:])
    private let work = Mutex<Task<Void, Never>?>(nil)

    static func register(_ bff: MockBFF, for id: String) {
        registry.withLock { $0[id] = bff }
    }

    static func bff(for url: URL?) -> MockBFF? {
        guard let host = url?.host(), host.hasSuffix("." + MockBFF.host) else { return nil }
        let id = String(host.dropLast(MockBFF.host.count + 1))
        return registry.withLock { $0[id] }
    }

    override public class func canInit(with request: URLRequest) -> Bool {
        bff(for: request.url) != nil
    }

    override public class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override public func startLoading() {
        let request = request
        guard let bff = Self.bff(for: request.url) else {
            client?.urlProtocol(self, didFailWithError: URLError(.unsupportedURL))
            return
        }
        nonisolated(unsafe) let owner = self
        let client = client
        let task = Task {
            let outcome = await bff.respond(to: request)
            guard !Task.isCancelled else { return }
            switch outcome {
            case .success(let (response, data)):
                client?.urlProtocol(owner, didReceive: response, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(owner, didLoad: data)
                client?.urlProtocolDidFinishLoading(owner)
            case .failure(let error):
                client?.urlProtocol(owner, didFailWithError: error)
            }
        }
        work.withLock { $0 = task }
    }

    override public func stopLoading() {
        work.withLock {
            $0?.cancel()
            $0 = nil
        }
    }
}
