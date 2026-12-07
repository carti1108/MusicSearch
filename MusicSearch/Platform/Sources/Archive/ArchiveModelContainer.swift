import Foundation
import SwiftData

/// 아카이브 SwiftData 컨테이너. 기존 앱과 같은 기본 저장소 위치를 쓰고, 열 때 V2로 옮긴다.
public enum ArchiveModelContainer {
    /// 앱 기본 저장소. 기존 앱(`ModelContainer(for: SDArchivedTrack.self)`)과 같은 위치다.
    public static func make() throws -> ModelContainer {
        try make(configuration: ModelConfiguration())
    }

    public static func make(url: URL) throws -> ModelContainer {
        try make(configuration: ModelConfiguration(url: url))
    }

    public static func make(inMemory: Bool) throws -> ModelContainer {
        try make(configuration: ModelConfiguration(isStoredInMemoryOnly: inMemory))
    }

    private static func make(configuration: ModelConfiguration) throws -> ModelContainer {
        try ModelContainer(
            for: Schema(versionedSchema: ArchiveSchemaV2.self),
            migrationPlan: ArchiveMigrationPlan.self,
            configurations: configuration
        )
    }
}
