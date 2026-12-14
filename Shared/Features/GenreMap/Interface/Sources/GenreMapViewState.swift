import SharedGenreMapDomain

public struct GenreMapViewState: Equatable, Sendable {
    /// 아카이브가 0건일 때 상단 안내(MAP-001).
    public static let emptyArchiveGuide = "첫 곡·앨범을 아카이브해 내 취향 좌표를 찍어보세요"
    /// 정책에 문구가 없다(open-questions OQ-MAP-001).
    public static let loadFailedMessage = "지도를 불러오지 못했습니다."

    /// 지도에 그리는 세부장르(전체), 지도 노드 순서.
    public var genres: [ClassifiedGenre]
    /// 대분류 이름을 둘 자리(MAP-001).
    public var categoryCenters: [GenreCategoryCenter]
    /// 내 영역끼리, 내 영역과 인접 미개척 사이의 연결선(MAP-001).
    public var connections: [GenreConnection]
    public var guide: String?
    public var isLoading: Bool
    public var errorMessage: String?
    public var sheet: GenreMapSheet?
    /// 처음 열 때 화면 가운데에 둘 세부장르(MAP-001). 내 영역이 없으면 nil이고 지도 가운데를 보인다.
    public var focusGenreID: String?

    public init(
        genres: [ClassifiedGenre] = [],
        categoryCenters: [GenreCategoryCenter] = [],
        connections: [GenreConnection] = [],
        guide: String? = nil,
        isLoading: Bool = false,
        errorMessage: String? = nil,
        sheet: GenreMapSheet? = nil,
        focusGenreID: String? = nil
    ) {
        self.genres = genres
        self.categoryCenters = categoryCenters
        self.connections = connections
        self.guide = guide
        self.isLoading = isLoading
        self.errorMessage = errorMessage
        self.sheet = sheet
        self.focusGenreID = focusGenreID
    }
}
