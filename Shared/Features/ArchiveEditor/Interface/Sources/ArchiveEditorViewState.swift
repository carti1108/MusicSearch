import SharedArchiveDomain

public struct ArchiveEditorViewState: Equatable, Sendable {
    /// "새 기록 추가" 또는 "기록 수정"(ARC-004).
    public var screenTitle: String
    public var draft: ArchiveItemDraft
    public var genres: [ArchiveEditorGenre]
    public var genreQuery: String
    public var genreCandidates: [ArchiveEditorGenre]
    /// 태그 입력칸(ARC-017-A).
    public var tagQuery: String
    /// 다른 기록에 쓴 태그 중 아직 달지 않고 입력이 들어간 것. 많이 쓴 순.
    public var tagSuggestions: [String]
    /// 내 체크리스트(ARC-022). 비어 있으면 체크 구역을 숨긴다.
    public var checklist: Checklist
    /// 고른 앨범의 수록곡 제목. 하이라이트 후보(ARC-019).
    public var albumTrackTitles: [String]
    /// 제목·아티스트가 있어야 켠다(ARC-001).
    public var isSaveEnabled: Bool
    public var isSaving: Bool
    public var alert: ArchiveEditorAlert?
    /// 처음 연 상태와 입력이 다르다. 뷰는 이 값과 `isSaving`으로 시트 쓸어내리기를 막는다(ARC-020).
    public var hasUnsavedChanges: Bool
    public var dismissConfirmation: ArchiveEditorDismissConfirmation?

    public init(
        screenTitle: String,
        draft: ArchiveItemDraft,
        genres: [ArchiveEditorGenre] = [],
        genreQuery: String = "",
        genreCandidates: [ArchiveEditorGenre] = [],
        tagQuery: String = "",
        tagSuggestions: [String] = [],
        checklist: Checklist = Checklist(items: []),
        albumTrackTitles: [String] = [],
        isSaveEnabled: Bool = false,
        isSaving: Bool = false,
        alert: ArchiveEditorAlert? = nil,
        hasUnsavedChanges: Bool = false,
        dismissConfirmation: ArchiveEditorDismissConfirmation? = nil
    ) {
        self.screenTitle = screenTitle
        self.draft = draft
        self.genres = genres
        self.genreQuery = genreQuery
        self.genreCandidates = genreCandidates
        self.tagQuery = tagQuery
        self.tagSuggestions = tagSuggestions
        self.checklist = checklist
        self.albumTrackTitles = albumTrackTitles
        self.isSaveEnabled = isSaveEnabled
        self.isSaving = isSaving
        self.alert = alert
        self.hasUnsavedChanges = hasUnsavedChanges
        self.dismissConfirmation = dismissConfirmation
    }
}
