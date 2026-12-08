import SharedArchiveDomain

/// 세부장르를 탭하면 뜨는 하단 시트(MAP-001).
public enum GenreMapSheet: Equatable, Sendable {
    case mine(MineGenreSheet)
    case unexplored(UnexploredGenreSheet)
}

/// 내 영역 세부장르. 대표작, 최근 메모, 기록 건수.
public struct MineGenreSheet: Equatable, Sendable {
    public let genreID: String
    public let displayName: String
    public let itemCount: Int
    /// 평점이 가장 높은 기록, 같으면 최근에 들은 것.
    public let representative: ArchiveItem?
    /// 메모가 있는 가장 최근 항목의 메모.
    public let recentMemo: String?

    public init(genreID: String, displayName: String, itemCount: Int, representative: ArchiveItem?, recentMemo: String?) {
        self.genreID = genreID
        self.displayName = displayName
        self.itemCount = itemCount
        self.representative = representative
        self.recentMemo = recentMemo
    }
}

/// 인접 미개척·원거리 세부장르. 인접 근거와 크레이트 진입.
public struct UnexploredGenreSheet: Equatable, Sendable {
    public let genreID: String
    public let displayName: String
    /// 인접 미개척이면 참, 원거리면 거짓.
    public let isAdjacent: Bool
    /// 이 장르를 이웃·계보로 가리키는 내 영역 세부장르 이름.
    public let connectedGenreNames: [String]
    /// 이 장르의 계보 중 내 영역 세부장르와 함께 가진 계보 이름.
    public let sharedLineageNames: [String]

    public init(genreID: String, displayName: String, isAdjacent: Bool, connectedGenreNames: [String], sharedLineageNames: [String]) {
        self.genreID = genreID
        self.displayName = displayName
        self.isAdjacent = isAdjacent
        self.connectedGenreNames = connectedGenreNames
        self.sharedLineageNames = sharedLineageNames
    }
}
