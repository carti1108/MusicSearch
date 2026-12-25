/// 곡 목록 화면의 30초 미리듣기 상태(COM-009). 목록에서 한 곡만 재생한다.
public enum TrackPreview<ID: Hashable & Sendable>: Equatable, Sendable {
    case idle
    /// 미리듣기 주소를 찾는 중.
    case loading(ID)
    /// 재생 중. `elapsed`는 지난 초.
    case playing(ID, elapsed: Double)

    public static var duration: Double { 30 }

    /// 찾거나 재생하는 곡.
    public var id: ID? {
        switch self {
        case .idle: nil
        case .loading(let id), .playing(let id, _): id
        }
    }
}
