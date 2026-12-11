import SharedCrateDomain

/// 미리듣기를 지원하지 않는 곡을 알린다(COM-009-F). 같은 곡을 거듭 눌러도 다시 알리도록 `sequence`가 늘어난다.
public struct PreviewUnavailableNotice: Equatable, Sendable {
    public let trackID: String
    public let sequence: Int

    public init(trackID: String, sequence: Int) {
        self.trackID = trackID
        self.sequence = sequence
    }
}

public struct GenreCrateViewState: Equatable, Sendable {
    /// 청음할 곡이 0건일 때(MAP-002).
    public static let unavailableMessage = "해당 장르의 청음 가능한 곡이 아직 없습니다."
    /// 그 밖의 실패. 정책에 문구가 없다(open-questions OQ-MAP-001).
    public static let failedMessage = "크레이트를 불러오지 못했습니다."
    /// COM-009-F 토스트 문구.
    public static let previewUnavailableMessage = "미리듣기를 지원하지 않는 곡입니다"
    /// 미리듣기 길이(초, COM-009).
    public static let previewDuration: Double = 30

    public var genreName: String
    public var isLoading: Bool
    public var tracks: [CrateTrack]
    /// 이 화면에서 하트로 저장한 곡. 화면을 닫을 때까지 크레이트에 남는다(MAP-002).
    public var likedTrackIDs: Set<String>
    /// 미리듣기 중인 곡. 없으면 nil.
    public var playingTrackID: String?
    /// 미리듣기를 재생한 시간(초). 멈추거나 끝나면 0.
    public var previewElapsed: Double
    public var previewUnavailable: PreviewUnavailableNotice?
    /// 목록 대신 보일 안내. 없으면 nil.
    public var message: String?
    public var isRetryAvailable: Bool

    public init(
        genreName: String,
        isLoading: Bool = false,
        tracks: [CrateTrack] = [],
        likedTrackIDs: Set<String> = [],
        playingTrackID: String? = nil,
        previewElapsed: Double = 0,
        previewUnavailable: PreviewUnavailableNotice? = nil,
        message: String? = nil,
        isRetryAvailable: Bool = false
    ) {
        self.genreName = genreName
        self.isLoading = isLoading
        self.tracks = tracks
        self.likedTrackIDs = likedTrackIDs
        self.playingTrackID = playingTrackID
        self.previewElapsed = previewElapsed
        self.previewUnavailable = previewUnavailable
        self.message = message
        self.isRetryAvailable = isRetryAvailable
    }
}
