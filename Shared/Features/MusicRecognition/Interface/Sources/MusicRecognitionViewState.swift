import SharedSearchDomain

/// 음악 인식 화면 상태(SRC-013).
public enum MusicRecognitionViewState: Equatable, Sendable {
    /// 듣고 있지 않다. 사용자가 취소했거나 인식기가 스스로 멈췄다.
    case ready
    case listening
    /// 인식한 곡을 카탈로그에서 찾는 중.
    case searching(RecognizedTrack)
    /// 기록할 곡 후보. 비어 있지 않다.
    case found(RecognizedTrack, candidates: [CatalogTrack])
    case failed(MusicRecognitionFailure)
}

public enum MusicRecognitionFailure: Equatable, Sendable {
    /// 맞는 곡이 없거나 듣는 시간 상한을 넘겼다.
    case notFound
    /// 곡은 알아냈지만 카탈로그 검색 결과가 0건이다.
    case notInCatalog(RecognizedTrack)
    case microphonePermissionDenied
    /// 인식 또는 카탈로그 검색의 응답을 받지 못했다.
    case networkFailed
}
