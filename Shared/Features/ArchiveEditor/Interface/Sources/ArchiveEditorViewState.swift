import SharedArchiveDomain

public struct ArchiveEditorViewState: Equatable, Sendable {
    /// "새 기록 추가" 또는 "기록 수정"(ARC-004).
    public var screenTitle: String
    /// 수정 모드에서는 검색 버튼을 숨긴다(ARC-004).
    public var isSearchAvailable: Bool
    public var draft: ArchiveItemDraft
    public var genres: [ArchiveEditorGenre]
    public var genreQuery: String
    public var genreCandidates: [ArchiveEditorGenre]
    /// 고른 앨범의 수록곡 제목. 하이라이트 후보(ARC-019).
    public var albumTrackTitles: [String]
    /// 제목·아티스트가 있어야 켠다(ARC-001).
    public var isSaveEnabled: Bool
    public var isSaving: Bool
    public var alert: ArchiveEditorAlert?

    public init(
        screenTitle: String,
        isSearchAvailable: Bool,
        draft: ArchiveItemDraft,
        genres: [ArchiveEditorGenre] = [],
        genreQuery: String = "",
        genreCandidates: [ArchiveEditorGenre] = [],
        albumTrackTitles: [String] = [],
        isSaveEnabled: Bool = false,
        isSaving: Bool = false,
        alert: ArchiveEditorAlert? = nil
    ) {
        self.screenTitle = screenTitle
        self.isSearchAvailable = isSearchAvailable
        self.draft = draft
        self.genres = genres
        self.genreQuery = genreQuery
        self.genreCandidates = genreCandidates
        self.albumTrackTitles = albumTrackTitles
        self.isSaveEnabled = isSaveEnabled
        self.isSaving = isSaving
        self.alert = alert
    }
}
