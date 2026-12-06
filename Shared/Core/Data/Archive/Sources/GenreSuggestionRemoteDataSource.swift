import SharedCommonDomain

/// 장르 제안 API(`POST /api/v1/genres/suggest`). 구현은 Infrastructure가 한다.
@MainActor
public protocol GenreSuggestionRemoteDataSource: AnyObject {
    func suggestGenres(_ request: SuggestRequestBody) async throws(BackendError) -> SuggestBody
}
