import SharedSearchDomain

public struct SearchViewState: Equatable, Sendable {
    /// 사용자가 입력한 그대로의 검색어.
    public var query: String
    public var isLoading: Bool
    public var tracks: [CatalogTrack]
    public var albums: [CatalogAlbum]
    /// 결과가 없거나 검색이 실패했을 때의 안내 문구(ARC-010).
    public var notice: String?
    /// 이미 아카이브에 있는 결과. 채운 하트로 그린다(ARC-003-D).
    public var savedResultIDs: Set<CatalogID>
    /// 마지막 하트 바로 저장·삭제. 기존 기록을 여는 경우는 남기지 않는다(ARC-003-D).
    public var heartFeedback: SearchHeartFeedback?
    /// 음악 인식 버튼을 보일지(SRC-013-B).
    public var canRecognizeMusic: Bool

    public init(
        query: String = "",
        isLoading: Bool = false,
        tracks: [CatalogTrack] = [],
        albums: [CatalogAlbum] = [],
        notice: String? = nil,
        savedResultIDs: Set<CatalogID> = [],
        heartFeedback: SearchHeartFeedback? = nil,
        canRecognizeMusic: Bool = false
    ) {
        self.query = query
        self.isLoading = isLoading
        self.tracks = tracks
        self.albums = albums
        self.notice = notice
        self.savedResultIDs = savedResultIDs
        self.heartFeedback = heartFeedback
        self.canRecognizeMusic = canRecognizeMusic
    }
}
