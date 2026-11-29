import Foundation

public enum TaycanCompanionError: Error, LocalizedError, Equatable, Sendable {
    case onFetch, onSave, onRemove
    case invalidInput(String)
    case missingRecord
    case persistence(String)
    case offline, timeout, decoding, unexpected
    case server(statusCode: Int)
    case notPluggedIn, invalidLimit
    case atLimit(Int)

    public var errorDescription: String? {
        switch self {
        case .onFetch: String(appLocalized: "Couldn't load the data. Try again.")
        case .onSave: String(appLocalized: "Couldn't save. Check the fields and try again.")
        case .onRemove: String(appLocalized: "Couldn't delete. Check the linked records.")
        case .invalidInput(let message), .persistence(let message): message
        case .missingRecord: String(appLocalized: "This record no longer exists. Refresh the list.")
        case .offline, .server, .decoding, .unexpected:
            String(appLocalized: "Couldn't reach your car")
        case .timeout: String(appLocalized: "This is taking too long. Try again.")
        case .notPluggedIn: String(appLocalized: "Plug in the car to start charging.")
        case .atLimit(let percent): String(appLocalized: "Already at the \(percent)% limit.")
        case .invalidLimit: String(appLocalized: "Choose a limit between 50% and 100%.")
        }
    }
}
