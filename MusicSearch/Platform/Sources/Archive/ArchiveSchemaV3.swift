import Foundation
import SharedArchiveDomain
import SwiftData

/// 내 체크리스트(ARC-022)를 담는 저장 구조. V2에 `checkIDs`만 더했다. 곡 전개 값 3개는 옮긴 뒤 읽지 않는다.
public enum ArchiveSchemaV3: VersionedSchema {
    public static let versionIdentifier = Schema.Version(3, 0, 0)
    public static var models: [any PersistentModel.Type] { [SDArchivedTrack.self] }

    @Model
    public final class SDArchivedTrack {
        @Attribute(.unique) public var id: UUID
        public var platformIDs: [String: String]
        public var coverImageData: Data?
        public var title: String
        public var artist: String
        public var genres: [String]
        public var label: String
        public var releaseDate: Date?
        public var listenDate: Date
        public var rating: Double
        public var memo: String?
        public var albumTitle: String?
        public var distributor: String?
        public var albumType: String?
        /// 폐지된 곡 전개 값(ARC-022). V2에서 옮길 때만 읽는다.
        public var isIntroGood: Bool
        public var isGoodUntilMiddle: Bool
        public var isGoodUntilEnd: Bool
        // V2에서 더한 속성. 기존 기록은 곡, 태그·앨범 연결 없음으로 옮겨진다.
        public var kind: String = "track"
        public var tags: [String] = []
        /// 폐지된 기준점(ARC-019). 저장 스키마를 바꾸지 않으려고 남겨 두고 읽지 않는다.
        public var isAnchor: Bool = false
        public var albumID: String?
        public var highlightTrackTitles: [String] = []
        public var artworkURL: String?
        // V3에서 더한 속성. 켠 체크 항목 ID(ARC-022).
        public var checkIDs: [String] = []

        public init(id: UUID, title: String, artist: String, label: String, listenDate: Date, rating: Double) {
            self.id = id
            self.platformIDs = [:]
            self.title = title
            self.artist = artist
            self.genres = []
            self.label = label
            self.listenDate = listenDate
            self.rating = rating
            self.isIntroGood = false
            self.isGoodUntilMiddle = false
            self.isGoodUntilEnd = false
        }
    }
}

/// V1 → V2는 속성 추가뿐이라 가벼운 이전이다. V2 → V3는 곡 전개 값을 기본 체크 항목 ID로 옮긴다(ARC-022).
public enum ArchiveMigrationPlan: SchemaMigrationPlan {
    public static var schemas: [any VersionedSchema.Type] {
        [ArchiveSchemaV1.self, ArchiveSchemaV2.self, ArchiveSchemaV3.self]
    }

    public static var stages: [MigrationStage] {
        [
            .lightweight(fromVersion: ArchiveSchemaV1.self, toVersion: ArchiveSchemaV2.self),
            .custom(fromVersion: ArchiveSchemaV2.self, toVersion: ArchiveSchemaV3.self, willMigrate: nil, didMigrate: moveProgressionToChecks),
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

/// 지금 쓰는 저장 구조.
public typealias ArchiveRecord = ArchiveSchemaV3.SDArchivedTrack
