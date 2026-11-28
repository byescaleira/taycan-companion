import Foundation
import SwiftData
import TaycanCompanionDomain

public struct TaycanCompanionDatabase: RepositoryProvider {
    public let modelContainer: ModelContainer
    let store: TaycanCompanionStore

    public init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        store = TaycanCompanionStore(modelContainer: modelContainer)
    }

    public static func open(inMemory: Bool = false, storeURL: URL? = nil) throws
        -> TaycanCompanionDatabase
    {
        let schema = Schema(versionedSchema: TaycanCompanionSchemaV1.self)
        let configuration =
            storeURL.map { ModelConfiguration(schema: schema, url: $0) }
            ?? ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return TaycanCompanionDatabase(
            modelContainer: try ModelContainer(
                for: schema, migrationPlan: TaycanCompanionMigrationPlan.self,
                configurations: configuration))
    }

    public var storeURL: URL? { modelContainer.configurations.first?.url }

    public var repositories: Repositories {
        Repositories(items: SwiftDataItemRepository(store: store))
    }
}
