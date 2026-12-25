import MSDesignSystem
import SharedFeatureMusicRecognitionInterface
import SharedSearchDomain

/// 음악 인식 화면 글자(SRC-013). 곡 후보를 보일 때를 뺀 모든 상태는 아이콘·안내·버튼 하나로 그린다.
struct MusicRecognitionGuide: Equatable {
    struct Button: Equatable {
        enum Action: Equatable {
            case send(MusicRecognitionViewAction)
            /// iOS 설정 앱의 이 앱 화면.
            case openSettings
        }

        let title: String
        let action: Action
    }

    let icon: DSIcon
    let title: String
    let message: String?
    /// 첫 번째가 주 버튼이다.
    let buttons: [Button]
    /// 듣거나 검색하는 중이라 아이콘을 움직인다.
    let isBusy: Bool

    private init(icon: DSIcon, title: String, message: String?, buttons: [Button], isBusy: Bool = false) {
        self.icon = icon
        self.title = title
        self.message = message
        self.buttons = buttons
        self.isBusy = isBusy
    }

    /// 곡 후보를 보일 때는 nil.
    init?(_ state: MusicRecognitionViewState) {
        switch state {
        case .ready:
            self.init(
                icon: .mic, title: "음악을 듣고 곡을 찾아요", message: "주변에서 나오는 음악을 들려주세요.",
                buttons: [Button(title: "듣기 시작", action: .send(.listenTapped))]
            )
        case .listening:
            self.init(
                icon: .mic, title: "듣고 있어요", message: "음악이 나오는 쪽으로 기기를 가까이 대 주세요.",
                buttons: [Self.cancel], isBusy: true
            )
        case .searching(let track):
            self.init(
                icon: .search, title: "찾은 곡을 검색하고 있어요", message: MusicRecognitionDisplay.trackText(track),
                buttons: [Self.cancel], isBusy: true
            )
        case .found:
            return nil
        case .failed(let failure):
            self.init(failure)
        }
    }

    private init(_ failure: MusicRecognitionFailure) {
        switch failure {
        case .notFound:
            self.init(
                icon: .note, title: "곡을 찾지 못했어요", message: "음악이 나오는 쪽으로 더 가까이 대고 다시 시도해 주세요.",
                buttons: [Self.retry]
            )
        case .notInCatalog(let track):
            self.init(
                icon: .search, title: "검색 결과가 없습니다.", message: MusicRecognitionDisplay.trackText(track),
                buttons: [Button(title: MusicRecognitionDisplay.listenAgainTitle, action: .send(.listenTapped))]
            )
        case .microphonePermissionDenied:
            self.init(
                icon: .mic, title: "마이크를 쓸 수 없어요", message: "설정에서 마이크 접근을 허용하면 음악을 듣고 곡을 찾을 수 있어요.",
                buttons: [Button(title: "설정 열기", action: .openSettings), Self.retry]
            )
        case .networkFailed:
            self.init(
                icon: .warning, title: "곡 정보를 불러오지 못했어요", message: "인터넷 연결을 확인하고 다시 시도해 주세요.",
                buttons: [Self.retry]
            )
        }
    }

    private static let cancel = Button(title: "취소", action: .send(.cancelTapped))
    private static let retry = Button(title: "다시 시도", action: .send(.retryTapped))
}

/// 곡 후보 목록과 제목 글자(SRC-013).
enum MusicRecognitionDisplay {
    static let title = "음악 인식"
    static let candidatesTitle = "기록할 곡을 골라 주세요"
    static let listenAgainTitle = "다시 듣기"

    static func trackText(_ track: RecognizedTrack) -> String { "\(track.title) · \(track.artist)" }

    /// 상태가 바뀔 때 VoiceOver로 읽는 글자.
    static func announcement(_ state: MusicRecognitionViewState) -> String {
        if case .found(let track, _) = state { return "\(trackText(track)), \(candidatesTitle)" }
        guard let guide = MusicRecognitionGuide(state) else { return "" }
        return [guide.title, guide.message].compactMap(\.self).joined(separator: ", ")
    }
}
