import SharedPresentation
import SharedSearchDomain

/// 단서 디깅 화면 상태(DIG-003).
public struct DiggingViewState: Equatable, Sendable {
    /// 출발점.
    public let originTitle: String
    public let originArtist: String
    public var content: DiggingContent
    /// 커버를 넘기는 화면(MAP-002)에서 가운데에 있는 발매. 발매를 목록으로 보일 때는 nil.
    public var coverID: CatalogID?
    /// 보이는 곡 중 크레이트에 있는 것(DIG-004-H).
    public var crateTrackIDs: Set<CatalogID>
    /// 크레이트에 담는 중인 곡. 담기 버튼을 누르지 못하게 한다.
    public var addingTrackIDs: Set<CatalogID>
    /// 크레이트에 담지 못한 횟수. 늘 때마다 뷰가 알린다.
    public var addFailureCount: Int
    public var preview: TrackPreview<CatalogID>
    /// 미리듣기가 없는 곡을 누른 횟수. 늘 때마다 뷰가 경고 진동과 토스트를 띄운다(COM-009-F).
    public var previewUnavailableCount: Int

    public init(
        originTitle: String,
        originArtist: String,
        content: DiggingContent = .linking,
        coverID: CatalogID? = nil,
        crateTrackIDs: Set<CatalogID> = [],
        addingTrackIDs: Set<CatalogID> = [],
        addFailureCount: Int = 0,
        preview: TrackPreview<CatalogID> = .idle,
        previewUnavailableCount: Int = 0
    ) {
        self.originTitle = originTitle
        self.originArtist = originArtist
        self.content = content
        self.coverID = coverID
        self.crateTrackIDs = crateTrackIDs
        self.addingTrackIDs = addingTrackIDs
        self.addFailureCount = addFailureCount
        self.preview = preview
        self.previewUnavailableCount = previewUnavailableCount
    }
}

public enum DiggingContent: Equatable, Sendable {
    /// 출발점의 발매를 찾는 중(DIG-006).
    case linking
    case linkFailed(DiggingFailure)
    /// 하나로 확실하지 않아 사용자가 고른다(DIG-006-D).
    case choosingRelease([CatalogAlbum])
    /// 단서 갈래(DIG-003-C). 아직 고르지 않았으면 `selected`와 `result`가 nil이다.
    case clues(selected: DiggingClue?, result: DiggingResult?)
}

/// 단서 하나를 따라가 찾은 것.
public enum DiggingResult: Equatable, Sendable {
    case loading
    case failed(DiggingFailure)
    case empty(DiggingEmptyReason)
    /// 무작위 순서(DIG-003-D). 비어 있지 않다.
    case releases([DiggingRelease])
    /// 비어 있지 않다.
    case tracks([CatalogTrack])
}

public struct DiggingRelease: Equatable, Identifiable, Sendable {
    public let album: CatalogAlbum
    /// 제목과 수록곡을 보인다. 커버를 넘기는 화면에서는 들추기 전까지 커버만 보인다.
    public var isExpanded: Bool
    /// 아직 불러오지 않았으면 nil.
    public var tracks: DiggingReleaseTracks?

    public var id: CatalogID { album.id }

    public init(album: CatalogAlbum, isExpanded: Bool = false, tracks: DiggingReleaseTracks? = nil) {
        self.album = album
        self.isExpanded = isExpanded
        self.tracks = tracks
    }
}

public enum DiggingReleaseTracks: Equatable, Sendable {
    case loading
    case failed(DiggingFailure)
    /// 수록곡을 모르는 발매면 비어 있다.
    case loaded([CatalogTrack])
}

/// 다시 시도할 수 있는 실패.
public enum DiggingFailure: Equatable, Sendable {
    case unavailable
    /// 출처의 요청 한도를 넘었다. 잠시 뒤 다시 하면 된다.
    case rateLimited
}

public enum DiggingEmptyReason: Equatable, Sendable {
    /// 출발점과 맞는 발매가 없어 아티스트를 알 수 없다(DIG-006-F).
    case releaseNotFound
    case noOtherAlbums
    /// 기록에 샘플 원곡을 적지 않았다.
    case noSampleSource
    /// 적은 샘플 원곡을 검색했지만 0건이다.
    case sampleSourceNotFound
    /// 세부장르로 찾은 발매가 0건이다(MAP-002).
    case noGenreReleases
}
