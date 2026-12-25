import Foundation
import SharedArchiveDomain
import SwiftData

/// V1 → V2와 V3 → V4는 속성·모델 추가뿐이라 가벼운 이전이다. V2 → V3는 곡 전개 값을 기본 체크 항목 ID로 옮긴다(ARC-022).
public enum ArchiveMigrationPlan: SchemaMigrationPlan {
    public static var schemas: [any VersionedSchema.Type] {
        [ArchiveSchemaV1.self, ArchiveSchemaV2.self, ArchiveSchemaV3.self, ArchiveSchemaV4.self]
    }

    public static var stages: [MigrationStage] {
        [
            .lightweight(fromVersion: ArchiveSchemaV1.self, toVersion: ArchiveSchemaV2.self),
            .custom(fromVersion: ArchiveSchemaV2.self, toVersion: ArchiveSchemaV3.self, willMigrate: nil, didMigrate: moveProgressionToChecks),
            .lightweight(fromVersion: ArchiveSchemaV3.self, toVersion: ArchiveSchemaV4.self),
        ]
    }

    private static func moveProgressionToChecks(_ context: ModelContext) throws {
        for track in try context.fetch(FetchDescriptor<ArchiveSchemaV3.SDArchivedTrack>()) {
            track.checkIDs = [
                track.isIntroGood ? ChecklistItemID.intro : nil,
                track.isGoodUntilMiddle ? ChecklistItemID.untilOneMinute : nil,
                track.isGoodUntilEnd ? ChecklistItemID.untilEnd : nil,
            ].compactMap { $0?.rawValue }
        }
        try context.save()
    }
}

/// 지금 쓰는 저장 구조. LocalDataSource 구현만 쓴다.
typealias ArchiveRecord = ArchiveSchemaV4.SDArchivedTrack
typealias CrateRecord = ArchiveSchemaV4.SDCrateTrack
