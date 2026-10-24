/// 트랙의 재생·보관 상태. 행과 카드가 같이 쓴다.
public enum DSTrackPlaybackState: Sendable, Equatable {
    case `default`
    case playing
    case saved

    var accessibilityText: String? {
        switch self {
        case .default: nil
        case .playing: "재생 중"
        case .saved: "보관됨"
        }
    }
}
