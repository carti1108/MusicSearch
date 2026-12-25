public enum MusicCatalogError: Error, Equatable, Sendable {
    /// 응답을 받지 못했거나 출처가 오류를 돌려줬다.
    case unavailable
    /// 출처의 요청 한도를 넘었다. 잠시 뒤 다시 하면 된다.
    case rateLimited
    case cancelled
    case malformedResponse
}
