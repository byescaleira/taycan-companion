import Foundation
import TaycanCompanionDomain

public struct GarageSelectionStore: Sendable {
    static let key = "taycancompanion.garage.selectedVehicle"
    private let suiteName: String?

    public init(suiteName: String? = nil) {
        self.suiteName = suiteName
    }

    public var selectedID: VehicleID? {
        get { defaults.string(forKey: Self.key).map(VehicleID.init(rawValue:)) }
        nonmutating set { defaults.set(newValue?.rawValue, forKey: Self.key) }
    }

    private var defaults: UserDefaults {
        suiteName.flatMap(UserDefaults.init(suiteName:)) ?? .standard
    }
}
