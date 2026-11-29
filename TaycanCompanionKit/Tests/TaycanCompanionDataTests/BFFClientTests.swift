import Foundation
import TaycanCompanionDomain
import Testing

@testable import TaycanCompanionData

struct BFFClientTests {
    func body(_ object: [String: Any]) -> Data {
        (try? JSONSerialization.data(withJSONObject: object)) ?? Data()
    }

    @Test func notPluggedInConflictIsTyped() {
        #expect(BFFClient.failure(409, body(["error": "not_plugged_in"])) == .notPluggedIn)
    }

    @Test func atLimitConflictCarriesTheLimit() {
        let data = body(["error": "at_limit", "limit_percent": 90])
        #expect(BFFClient.failure(409, data) == .atLimit(90))
    }

    @Test func invalidLimitIsTyped() {
        #expect(BFFClient.failure(422, body(["error": "invalid_limit"])) == .invalidLimit)
    }

    @Test func otherFailuresKeepTheStatusCode() {
        #expect(BFFClient.failure(500, Data()) == .server(statusCode: 500))
        #expect(BFFClient.failure(409, body(["error": "other"])) == .server(statusCode: 409))
    }

    @Test(arguments: [
        (URLError.Code.timedOut, TaycanCompanionError.timeout),
        (.notConnectedToInternet, .offline), (.cannotFindHost, .offline),
        (.badServerResponse, .unexpected),
    ])
    func transportErrorsAreMapped(code: URLError.Code, expected: TaycanCompanionError) {
        #expect(BFFClient.map(URLError(code)) as? TaycanCompanionError == expected)
    }

    @Test func cancellationStaysCancellation() {
        #expect(BFFClient.map(URLError(.cancelled)) is CancellationError)
    }
}
