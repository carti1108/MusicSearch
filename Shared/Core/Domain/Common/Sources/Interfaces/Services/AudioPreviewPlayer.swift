/// 30초 미리듣기 재생 중에 오는 일(COM-009).
public enum AudioPreviewEvent: Equatable, Sendable {
    /// 재생한 시간(초).
    case progress(seconds: Double)
    /// 30초 끝까지 재생했다.
    case finished
    /// 음원을 불러오지 못했거나 재생하다 끊겼다.
    case failed
    /// 전화·Siri·다른 앱 재생 같은 끼어들기, 또는 잠금화면·이어폰의 일시정지로 멈췄다(COM-009-J·K).
    case interrupted
}

/// 잠금화면·제어 센터에 보일 곡 정보(COM-009-J).
public struct AudioPreviewInfo: Equatable, Sendable {
    public let title: String
    public let artist: String
    public let artworkURL: String?

    public init(title: String, artist: String, artworkURL: String?) {
        self.title = title
        self.artist = artist
        self.artworkURL = artworkURL
    }
}

/// 30초 미리듣기 재생기의 포트(COM-009). 플랫폼이 구현한다.
/// 앱 전체에서 하나만 재생한다(COM-009-E): 새로 재생하면 이전 재생은 멈추고 그 스트림은 끝난다.
/// 멈추면 다른 앱 오디오가 다시 재생되게 알린다(COM-009-I).
@MainActor
public protocol AudioPreviewPlayer: AnyObject {
    /// `url`을 재생하고, 진행·끝·실패·끊김을 스트림으로 알린다. 멈추거나 다른 곡을 재생하면 스트림이 끝난다.
    func play(url: String, info: AudioPreviewInfo) -> AsyncStream<AudioPreviewEvent>
    /// 부드럽게 줄이며 멈춘다.
    func stop()
}
