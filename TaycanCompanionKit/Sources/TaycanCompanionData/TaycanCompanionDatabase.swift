import Foundation
import SwiftData
import TaycanCompanionDomain

public struct TaycanCompanionDatabase: RepositoryProvider {
    public static let cloudContainer = "iCloud.taycancompanion"
    public let modelContainer: ModelContainer
    let store: TaycanCompanionStore

    public init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        store = TaycanCompanionStore(modelContainer: modelContainer)
    }

    public static func open(inMemory: Bool = false, cloudSync: Bool = true, storeURL: URL? = nil)
        throws -> TaycanCompanionDatabase
    {
        let schema = Schema(versionedSchema: TaycanCompanionSchemaV1.self)
        let database: ModelConfiguration.CloudKitDatabase =
            inMemory || !cloudSync ? .none : .private(cloudContainer)
        let configuration = cloudConfiguration(
            schema: schema, inMemory: inMemory, database: database, storeURL: storeURL)
        return TaycanCompanionDatabase(
            modelContainer: try ModelContainer(
                for: schema, migrationPlan: TaycanCompanionMigrationPlan.self,
                configurations: configuration))
    }

    static let cloudConfigurationName = "TaycanCompanion"

    static func cloudConfiguration(
        schema: Schema, inMemory: Bool, database: ModelConfiguration.CloudKitDatabase,
        storeURL: URL?
    ) -> ModelConfiguration {
        if let storeURL {
            return ModelConfiguration(
                cloudConfigurationName, schema: schema, url: storeURL, cloudKitDatabase: database)
        }
        return ModelConfiguration(
            cloudConfigurationName, schema: schema, isStoredInMemoryOnly: inMemory,
            groupContainer: .none, cloudKitDatabase: database)
    }

    public var storeURL: URL? { modelContainer.configurations.first?.url }

    public var repositories: Repositories {
        Repositories(items: SwiftDataItemRepository(store: store))
    }
}
