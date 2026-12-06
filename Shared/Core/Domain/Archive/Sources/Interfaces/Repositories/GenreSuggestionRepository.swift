import SharedCommonDomain

/// 백엔드 장르 제안 API의 포트(REC-001-E). 일치하는 세부장르가 없으면 빈 목록.
@MainActor
public protocol GenreSuggestionRepository: AnyObject {
    func suggestGenres(title: String, artist: String) async throws(BackendError) -> [GenreSuggestion]
}
