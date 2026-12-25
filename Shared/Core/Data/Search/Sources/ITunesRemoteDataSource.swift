/// iTunes Search API(`/search`, `/lookup`). 구현은 Infrastructure가 한다.
@MainActor
public protocol ITunesRemoteDataSource: AnyObject {
    func search(term: String, entity: ITunesEntity, limit: Int, country: String) async throws(ITunesRemoteError) -> ITunesBody
    func lookup(id: String, entity: ITunesEntity, limit: Int, country: String) async throws(ITunesRemoteError) -> ITunesBody
}

/// iTunes 결과 종류(`entity` 파라미터 값).
public enum ITunesEntity: String, Sendable {
    case song
    case album
}

/// iTunes 호출 실패. 미지원 지역(HTTP 400)은 재검색 여부를 정하도록 따로 나눈다(ARC-010).
public enum ITunesRemoteError: Error, Equatable, Sendable {
    case cancelled
    case unreachable
    case unsupportedRegion
    /// 분당 요청 한도를 넘어 iTunes가 거절했다.
    case rateLimited
    case badStatus
    case malformedResponse
}
