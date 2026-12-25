import Foundation
import SwiftData

/// 디깅 값을 담는 저장 구조(#118). V3 기록에 샘플 원곡(DIG-007)과 발견 경로(DIG-005)를 더하고, 크레이트(DIG-004)를 새로 둔다.
/// 더한 속성은 모두 없을 수 있는 값이라 가벼운 이전으로 옮긴다.
public enum ArchiveSchemaV4: VersionedSchema {
    public static let versionIdentifier = Schema.Version(4, 0, 0)
    public static var models: [any PersistentModel.Type] { [SDArchivedTrack.self, SDCrateTrack.self] }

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
        // V4에서 더한 속성. 기존 기록은 샘플 원곡과 발견 경로가 없다(DIG-005-D, DIG-007-E).
        public var sampleArtist: String?
        public var sampleTitle: String?
        public var discoveryOriginTitle: String?
        public var discoveryOriginArtist: String?
        public var discoveryClue: String?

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

    /// 크레이트에 담은 곡(DIG-004). 기록과 모델을 나눠 아카이브 목록·통계에 섞이지 않게 한다(DIG-004-G).
    @Model
    public final class SDCrateTrack {
        @Attribute(.unique) public var id: UUID
        public var title: String
        public var artist: String
        public var albumTitle: String?
        public var artworkURL: String?
        /// 발매일. 시간대에 따라 날짜가 밀리지 않도록 1970-01-01부터의 일수로 둔다.
        public var releaseDay: Int?
        public var platformIDs: [String: String]
        public var discoveryOriginTitle: String
        public var discoveryOriginArtist: String
        public var discoveryClue: String
        public var addedAt: Date

        public init(
            id: UUID,
            title: String,
            artist: String,
            albumTitle: String?,
            artworkURL: String?,
            releaseDay: Int?,
            platformIDs: [String: String],
            discoveryOriginTitle: String,
            discoveryOriginArtist: String,
            discoveryClue: String,
            addedAt: Date
        ) {
            self.id = id
            self.title = title
            self.artist = artist
            self.albumTitle = albumTitle
            self.artworkURL = artworkURL
            self.releaseDay = releaseDay
            self.platformIDs = platformIDs
            self.discoveryOriginTitle = discoveryOriginTitle
            self.discoveryOriginArtist = discoveryOriginArtist
            self.discoveryClue = discoveryClue
            self.addedAt = addedAt
        }
    }
}
