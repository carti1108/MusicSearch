import Foundation
import SwiftData

/// 피벗 전 아카이브 저장 구조. 기존 앱(`ArchiveData`)의 `SDArchivedTrack`과 이름·속성이 같아야 기존 저장소를 연다.
/// 이 정의는 바꾸지 않는다. 바꿀 것은 새 버전 스키마로 만든다.
public enum ArchiveSchemaV1: VersionedSchema {
    public static let versionIdentifier = Schema.Version(1, 0, 0)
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

        public init(
            id: UUID,
            platformIDs: [String: String],
            coverImageData: Data?,
            title: String,
            artist: String,
            genres: [String],
            label: String,
            releaseDate: Date?,
            listenDate: Date,
            rating: Double,
            memo: String?,
            albumTitle: String?,
            distributor: String?,
            albumType: String?,
            isIntroGood: Bool,
            isGoodUntilMiddle: Bool,
            isGoodUntilEnd: Bool
        ) {
            self.id = id
            self.platformIDs = platformIDs
            self.coverImageData = coverImageData
            self.title = title
            self.artist = artist
            self.genres = genres
            self.label = label
            self.releaseDate = releaseDate
            self.listenDate = listenDate
            self.rating = rating
            self.memo = memo
            self.albumTitle = albumTitle
            self.distributor = distributor
            self.albumType = albumType
            self.isIntroGood = isIntroGood
            self.isGoodUntilMiddle = isGoodUntilMiddle
            self.isGoodUntilEnd = isGoodUntilEnd
        }
    }
}
