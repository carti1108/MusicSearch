import SharedArchiveDomain

public struct ArchiveViewState: Equatable, Sendable {
    /// 필터를 적용한 목록, 청취일 최신순(ARC-008).
    public var items: [ArchiveItem]
    /// 필터와 무관한 전체 건수.
    public var totalCount: Int
    /// 최빈 장르. 없으면 "없음"(ARC-008).
    public var topGenreName: String
    /// 필터 칩으로 보일 장르 ID, 이름순.
    public var genreIDs: [String]
    /// 필터 시트에 보일 태그, 많이 쓴 순(ARC-017-C).
    public var tags: [String]
    public var filter: ArchiveListFilter
    /// 필터 시트의 체크 칩(ARC-022). 비어 있으면 숨긴다.
    public var checklist: Checklist
    /// 캐러셀·리스트·앨범 벽(ARC-021).
    public var displayMode: ArchiveDisplayMode

    public init(
        items: [ArchiveItem] = [],
        totalCount: Int = 0,
        topGenreName: String = "없음",
        genreIDs: [String] = [],
        tags: [String] = [],
        filter: ArchiveListFilter = ArchiveListFilter(),
        checklist: Checklist = Checklist(items: []),
        displayMode: ArchiveDisplayMode = .carousel
    ) {
        self.items = items
        self.totalCount = totalCount
        self.topGenreName = topGenreName
        self.genreIDs = genreIDs
        self.tags = tags
        self.filter = filter
        self.checklist = checklist
        self.displayMode = displayMode
    }
}
