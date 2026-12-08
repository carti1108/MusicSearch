import Foundation
import SwiftData

/// 곡·앨범 연결 아카이브(ARC-019, ADR-0015) 저장 구조. V1에 속성만 더했고, 더한 속성은 모두 기본값이 있어 가벼운 이전으로 옮긴다.
public enum ArchiveSchemaV2: VersionedSchema {
    public static let versionIdentifier = Schema.Version(2, 0, 0)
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

/// V1 → V2는 속성 추가뿐이라 가벼운 이전 한 단계다.
public enum ArchiveMigrationPlan: SchemaMigrationPlan {
    public static var schemas: [any VersionedSchema.Type] { [ArchiveSchemaV1.self, ArchiveSchemaV2.self] }
    public static var stages: [MigrationStage] {
        [.lightweight(fromVersion: ArchiveSchemaV1.self, toVersion: ArchiveSchemaV2.self)]
    }
}

/// 지금 쓰는 저장 구조.
public typealias ArchiveRecord = ArchiveSchemaV2.SDArchivedTrack
