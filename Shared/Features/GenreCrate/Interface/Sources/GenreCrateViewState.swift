import SharedCrateDomain

public struct GenreCrateViewState: Equatable, Sendable {
    /// 청음할 곡이 0건일 때(MAP-002).
    public static let unavailableMessage = "해당 장르의 청음 가능한 곡이 아직 없습니다."
    /// 그 밖의 실패. 정책에 문구가 없다(open-questions OQ-MAP-001).
    public static let failedMessage = "크레이트를 불러오지 못했습니다."

    public var genreName: String
    public var isLoading: Bool
    public var tracks: [CrateTrack]
    /// 이 화면에서 하트로 저장한 곡. 화면을 닫을 때까지 크레이트에 남는다(MAP-002).
    public var likedTrackIDs: Set<String>
    /// 목록 대신 보일 안내. 없으면 nil.
    public var message: String?
    public var isRetryAvailable: Bool

    public init(
        genreName: String,
        isLoading: Bool = false,
        tracks: [CrateTrack] = [],
        likedTrackIDs: Set<String> = [],
        message: String? = nil,
        isRetryAvailable: Bool = false
    ) {
        self.genreName = genreName
        self.isLoading = isLoading
        self.tracks = tracks
        self.likedTrackIDs = likedTrackIDs
        self.message = message
        self.isRetryAvailable = isRetryAvailable
    }
}
