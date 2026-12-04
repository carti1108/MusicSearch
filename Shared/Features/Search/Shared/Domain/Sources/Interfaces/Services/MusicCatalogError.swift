public enum MusicCatalogError: Error, Equatable, Sendable {
    /// 응답을 받지 못했거나 출처가 오류를 돌려줬다.
    case unavailable
    case cancelled
    case malformedResponse
}
