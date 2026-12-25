import SharedArchiveDomain

/// 세부장르를 탭하면 뜨는 하단 시트(MAP-001).
public enum GenreMapSheet: Equatable, Sendable {
    case mine(MineGenreSheet)
    case unexplored(UnexploredGenreSheet)
    case distant(DistantGenreSheet)

    public var genreID: String {
        switch self {
        case .mine(let sheet): sheet.genreID
        case .unexplored(let sheet): sheet.genreID
        case .distant(let sheet): sheet.genreID
        }
    }

    public var displayName: String {
        switch self {
        case .mine(let sheet): sheet.displayName
        case .unexplored(let sheet): sheet.displayName
        case .distant(let sheet): sheet.displayName
        }
    }
}

/// 내 영역 세부장르. 저장한 기록 목록.
public struct MineGenreSheet: Equatable, Sendable {
    public let genreID: String
    public let displayName: String
    public let itemCount: Int
    /// 그 장르로 저장한 곡·앨범 기록, 최근에 들은 순(MAP-001).
    public let items: [ArchiveItem]

    public init(genreID: String, displayName: String, itemCount: Int, items: [ArchiveItem]) {
        self.genreID = genreID
        self.displayName = displayName
        self.itemCount = itemCount
        self.items = items
    }
}

/// 인접 미개척 세부장르. 인접 근거.
public struct UnexploredGenreSheet: Equatable, Sendable {
    public let genreID: String
    public let displayName: String
    /// 이 장르를 이웃·계보로 가리키는 내 영역 세부장르 이름.
    public let connectedGenreNames: [String]

    public init(genreID: String, displayName: String, connectedGenreNames: [String]) {
        self.genreID = genreID
        self.displayName = displayName
        self.connectedGenreNames = connectedGenreNames
    }
}

/// 원거리 세부장르. 가까운 장르(MAP-001).
public struct DistantGenreSheet: Equatable, Sendable {
    public let genreID: String
    public let displayName: String
    /// 그 장르의 `neighborIds` 이름, 유사도 순.
    public let nearbyGenreNames: [String]

    public init(genreID: String, displayName: String, nearbyGenreNames: [String]) {
        self.genreID = genreID
        self.displayName = displayName
        self.nearbyGenreNames = nearbyGenreNames
    }
}
