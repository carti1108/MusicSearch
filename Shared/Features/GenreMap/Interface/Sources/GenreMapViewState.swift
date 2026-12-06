import SharedGenreMapDomain

public struct GenreMapViewState: Equatable, Sendable {
    /// 아카이브가 0건일 때 상단 안내(MAP-001).
    public static let emptyArchiveGuide = "첫 곡·앨범을 아카이브해 내 취향 좌표를 찍어보세요"
    /// 정책에 문구가 없다(open-questions OQ-MAP-001).
    public static let loadFailedMessage = "지도를 불러오지 못했습니다."

    public var scope: MapScope
    /// 보기 범위에 드는 세부장르, 지도 노드 순서.
    public var genres: [ClassifiedGenre]
    public var guide: String?
    public var isLoading: Bool
    public var errorMessage: String?
    public var sheet: GenreMapSheet?

    public init(
        scope: MapScope = .all,
        genres: [ClassifiedGenre] = [],
        guide: String? = nil,
        isLoading: Bool = false,
        errorMessage: String? = nil,
        sheet: GenreMapSheet? = nil
    ) {
        self.scope = scope
        self.genres = genres
        self.guide = guide
        self.isLoading = isLoading
        self.errorMessage = errorMessage
        self.sheet = sheet
    }
}
