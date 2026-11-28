import Foundation
import SwiftData

public enum TaycanCompanionSchemaV1: VersionedSchema {
    public static var versionIdentifier: Schema.Version { .init(1, 0, 0) }
    public static var models: [any PersistentModel.Type] {
        [ItemEntity.self]
    }
}

public enum TaycanCompanionMigrationPlan: SchemaMigrationPlan {
    public static var schemas: [any VersionedSchema.Type] {
        [TaycanCompanionSchemaV1.self]
    }
    public static var stages: [MigrationStage] {
        []
    }
}
