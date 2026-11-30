import Foundation

enum SnapshotDevice {
    static let name = "iPhone 17 Pro"
    static let system = OperatingSystemVersion(majorVersion: 26, minorVersion: 5, patchVersion: 0)
    static let reason = "Snapshots run on the reference simulator: iPhone 17 Pro, iOS 26.5"

    static var isReference: Bool {
        let environment = ProcessInfo.processInfo.environment
        let version = ProcessInfo.processInfo.operatingSystemVersion
        return environment["SIMULATOR_DEVICE_NAME"] == name
            && version.majorVersion == system.majorVersion
            && version.minorVersion == system.minorVersion
    }

    static var isRequired: Bool {
        ProcessInfo.processInfo.environment["TAYCANCOMPANION_SNAPSHOTS"] == "required"
    }

    static var previewFolder: String? {
        guard ProcessInfo.processInfo.environment["TAYCANCOMPANION_SNAPSHOTS"] == "preview" else {
            return nil
        }
        return URL.temporaryDirectory.appending(path: "snapshot-preview").path()
    }

    static var shouldRun: Bool { isReference || isRequired || previewFolder != nil }
}
