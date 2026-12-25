public enum MusicRecognizerError: Error, Equatable, Sendable {
    /// 사용자가 마이크 권한을 거부했다.
    case microphonePermissionDenied
    /// 들었지만 맞는 곡을 찾지 못했다.
    case notFound
    /// 응답을 받지 못했거나 인식 출처가 오류를 돌려줬다.
    case networkFailed
    case cancelled
}
