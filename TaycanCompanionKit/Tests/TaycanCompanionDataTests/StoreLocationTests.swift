import Foundation
import SwiftData
import Testing

@testable import TaycanCompanionData

struct StoreLocationTests {
    @Test func theStoreHasItsOwnNameInTheAppContainer() {
        let configuration = TaycanCompanionDatabase.cloudConfiguration(
            schema: Schema(versionedSchema: TaycanCompanionSchemaV1.self), inMemory: false,
            database: .none, storeURL: nil)
        #expect(configuration.name == "TaycanCompanion")
        #expect(configuration.url.lastPathComponent == "TaycanCompanion.store")
        #expect(configuration.url.lastPathComponent != "default.store")
        #expect(
            configuration.url.deletingLastPathComponent().standardizedFileURL
                == URL.applicationSupportDirectory.standardizedFileURL)
    }

    @Test func aGivenURLKeepsTheName() {
        let url = FileManager.default.temporaryDirectory.appending(path: "Custom.store")
        let configuration = TaycanCompanionDatabase.cloudConfiguration(
            schema: Schema(versionedSchema: TaycanCompanionSchemaV1.self), inMemory: false,
            database: .none, storeURL: url)
        #expect(configuration.name == "TaycanCompanion")
        #expect(configuration.url == url)
    }
}
