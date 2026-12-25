import MSDesignSystem
import SharedFeatureDiggingInterface
import SharedSearchDomain

/// 목록 대신 보이는 안내(DIG-003-J): 찾는 중, 실패, 빈 상태.
struct DiggingGuide: Equatable {
    let icon: DSIcon
    let title: String
    let message: String?
    /// `다시 시도`를 눌렀을 때 보낼 동작. 다시 해도 같은 빈 상태에는 없다.
    let retry: DiggingViewAction?
    /// 찾는 중이라 아이콘을 움직인다.
    let isBusy: Bool

    private init(icon: DSIcon, title: String, message: String?, retry: DiggingViewAction? = nil, isBusy: Bool = false) {
        self.icon = icon
        self.title = title
        self.message = message
        self.retry = retry
        self.isBusy = isBusy
    }

    /// 목록이나 로딩 표시를 보일 때는 nil.
    init?(_ content: DiggingContent) {
        switch content {
        case .linking:
            self.init(icon: .search, title: "발매를 찾고 있어요", message: nil, isBusy: true)
        case .linkFailed(let failure):
            self.init(failure, retry: .linkRetryTapped)
        case .choosingRelease:
            return nil
        case .clues(_, nil):
            self.init(icon: .search, title: "단서를 골라 주세요", message: "따라갈 단서를 고르면 들어 볼 곡이 나와요.")
        case .clues(_, .failed(let failure)):
            self.init(failure, retry: .clueRetryTapped)
        case .clues(_, .empty(let reason)):
            self.init(reason)
        case .clues(_, .loading), .clues(_, .releases), .clues(_, .tracks):
            return nil
        }
    }

    private init(_ failure: DiggingFailure, retry: DiggingViewAction) {
        switch failure {
        case .unavailable:
            self.init(icon: .warning, title: "불러오지 못했어요", message: "인터넷 연결을 확인하고 다시 시도해 주세요.", retry: retry)
        case .rateLimited:
            self.init(icon: .warning, title: "요청이 많아 잠시 멈췄어요", message: "1분쯤 뒤에 다시 시도해 주세요.", retry: retry)
        }
    }

    private init(_ reason: DiggingEmptyReason) {
        switch reason {
        case .releaseNotFound:
            self.init(icon: .search, title: "다른 앨범을 찾지 못했어요", message: "기록과 맞는 발매가 없어서 이 아티스트의 앨범을 볼 수 없어요.")
        case .noOtherAlbums:
            self.init(icon: .note, title: "다른 앨범이 없어요", message: "이 아티스트의 다른 앨범을 찾지 못했어요.")
        case .noSampleSource:
            self.init(icon: .note, title: "샘플 원곡을 적지 않았어요", message: "기록 시트의 샘플 원곡 칸에 적으면 여기서 들어 볼 수 있어요.")
        case .sampleSourceNotFound:
            self.init(icon: .search, title: "샘플 원곡을 찾지 못했어요", message: "기록에 적은 아티스트와 곡 제목을 확인해 주세요.")
        case .noGenreReleases:
            self.init(icon: .search, title: "이 장르의 발매를 찾지 못했어요", message: "다른 장르를 골라 보세요.")
        }
    }

    /// 상태가 바뀔 때 VoiceOver로 읽는 글자.
    var announcement: String { [title, message].compactMap(\.self).joined(separator: ", ") }
}

/// 디깅 화면 글자(DIG-003, MAP-002).
enum DiggingDisplay {
    static let crateTitle = "크레이트"
    static let chooseReleaseTitle = "같은 발매를 골라 주세요"
    static let emptyTracksTitle = "들을 수 있는 수록곡이 없어요"
    static let tracksFailedTitle = "수록곡을 불러오지 못했어요"
    static let retryTitle = "다시 시도"
    static let addFailureMessage = "크레이트에 담지 못했어요"
    static let previewUnavailableMessage = "미리듣기를 지원하지 않는 곡입니다"
    static let coverHint = "커버를 눌러 들춰 보세요"

    /// 장르 지도에서 시작했으면 고른 세부장르 이름을 제목으로 쓴다.
    static func title(_ state: DiggingViewState?) -> String {
        guard case .clues(.genre(let name), _) = state?.content else { return "디깅" }
        return name
    }

    /// 장르 지도에서 시작하면 아티스트가 없다.
    static func originText(_ state: DiggingViewState) -> String {
        [state.originTitle, state.originArtist].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// 들추기 전에는 제목을 읽지 않는다(MAP-002-C).
    static func coverLabel(_ release: DiggingRelease, position: Int, count: Int) -> String {
        release.isExpanded ? "\(release.album.title), \(release.album.artist)" : "앨범 커버, \(count)장 중 \(position)번째"
    }

    /// 발매연도와 곡 수. 모르는 값은 뺀다.
    static func releaseSubtitle(_ album: CatalogAlbum) -> String {
        [album.artist, album.releaseDate.map { "\($0.year)" }, album.trackCount.map { "\($0)곡" }]
            .compactMap(\.self).joined(separator: " · ")
    }

    static func trackSubtitle(_ track: CatalogTrack) -> String {
        [track.artist, track.albumTitle].compactMap(\.self).joined(separator: " · ")
    }

    static func addButtonLabel(_ track: CatalogTrack, isInCrate: Bool) -> String {
        isInCrate ? "크레이트에 있음, \(track.title)" : "크레이트에 담기, \(track.title)"
    }
}
