import SharedArchiveDomain

/// 디깅의 출발점(DIG-003-A): 저장한 곡·앨범 기록 또는 크레이트에 담은 곡.
public enum DiggingOrigin: Equatable, Sendable {
    case record(ArchiveItem)
    case crateItem(CrateItem)

    public var title: String {
        switch self {
        case .record(let item): item.title
        case .crateItem(let item): item.track.title
        }
    }

    public var artist: String {
        switch self {
        case .record(let item): item.artist
        case .crateItem(let item): item.track.artist
        }
    }

    /// 발매를 찾을 앨범 이름(DIG-006-B). 앨범 기록은 제목이 곧 앨범 이름이다.
    public var albumTitle: String? {
        switch self {
        case .record(let item): item.kind == .album ? item.title : item.albumTitle
        case .crateItem(let item): item.track.albumTitle
        }
    }

    /// 기록에 적은 샘플 원곡(DIG-007). 크레이트의 곡에는 적는 칸이 없다.
    public var sampleSource: SampleSource? {
        switch self {
        case .record(let item): item.sampleSource
        case .crateItem: nil
        }
    }

    /// 이미 연결한 발매(DIG-006-E). 있으면 다시 찾지 않는다.
    public var releaseLink: ReleaseLink? {
        switch self {
        case .record(let item): ReleaseLink(platformIDs: item.platformIDs)
        case .crateItem(let item): ReleaseLink(platformIDs: item.track.platformIDs)
        }
    }

    /// 이 출발점에서 `clue`를 따라가 찾은 곡의 발견 경로(DIG-005-A).
    public func discoveryPath(following clue: DiggingClue) -> DiscoveryPath {
        DiscoveryPath(originTitle: title, originArtist: artist, clue: clue.title)
    }
}
