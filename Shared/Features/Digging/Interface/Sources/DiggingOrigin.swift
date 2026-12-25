import SharedArchiveDomain

/// 디깅의 출발점(DIG-003-A): 저장한 곡·앨범 기록, 크레이트에 담은 곡, 장르 지도에서 고른 세부장르(MAP-002).
public enum DiggingOrigin: Equatable, Sendable {
    case record(ArchiveItem)
    case crateItem(CrateItem)
    case genre(name: String)

    public var title: String {
        switch self {
        case .record(let item): item.title
        case .crateItem(let item): item.track.title
        case .genre: "장르 지도"
        }
    }

    /// 장르 지도에는 아티스트가 없어 비어 있다.
    public var artist: String {
        switch self {
        case .record(let item): item.artist
        case .crateItem(let item): item.track.artist
        case .genre: ""
        }
    }

    /// 발매를 찾을 앨범 이름(DIG-006-B). 앨범 기록은 제목이 곧 앨범 이름이다.
    public var albumTitle: String? {
        switch self {
        case .record(let item): item.kind == .album ? item.title : item.albumTitle
        case .crateItem(let item): item.track.albumTitle
        case .genre: nil
        }
    }

    /// 기록에 적은 샘플 원곡(DIG-007). 크레이트의 곡에는 적는 칸이 없다.
    public var sampleSource: SampleSource? {
        switch self {
        case .record(let item): item.sampleSource
        case .crateItem, .genre: nil
        }
    }

    /// 이미 연결한 발매(DIG-006-E). 있으면 다시 찾지 않는다.
    public var releaseLink: ReleaseLink? {
        switch self {
        case .record(let item): ReleaseLink(platformIDs: item.platformIDs)
        case .crateItem(let item): ReleaseLink(platformIDs: item.track.platformIDs)
        case .genre: nil
        }
    }

    /// 시작할 때 이미 정해진 단서. 있으면 발매를 연결하거나 단서를 고르지 않고 바로 따라간다.
    public var presetClue: DiggingClue? {
        switch self {
        case .genre(let name): .genre(name)
        case .record, .crateItem: nil
        }
    }

    /// 이 출발점에서 `clue`를 따라가 찾은 곡의 발견 경로(DIG-005-A).
    public func discoveryPath(following clue: DiggingClue) -> DiscoveryPath {
        DiscoveryPath(originTitle: title, originArtist: artist, clue: clue.title)
    }
}
