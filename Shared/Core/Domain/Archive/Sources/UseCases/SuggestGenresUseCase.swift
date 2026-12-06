import SharedCommonDomain

/// 곡·앨범의 세부장르를 서버에 제안받는다(ARC-015). 일치하는 장르가 없으면 빈 목록.
@MainActor
public protocol SuggestGenresUseCase: AnyObject {
    func execute(title: String, artist: String) async throws(BackendError) -> [GenreSuggestion]
}
