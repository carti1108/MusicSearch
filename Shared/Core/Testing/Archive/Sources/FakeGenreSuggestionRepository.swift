import SharedArchiveDomain
import SharedCommonDomain

/// 정해 둔 결과를 돌려주는 가짜 저장소.
@MainActor
public final class FakeGenreSuggestionRepository: GenreSuggestionRepository {
    public var suggestResult: Result<[GenreSuggestion], BackendError>

    public init(suggest: Result<[GenreSuggestion], BackendError> = .success([])) {
        suggestResult = suggest
    }

    public func suggestGenres(title: String, artist: String) async throws(BackendError) -> [GenreSuggestion] { try suggestResult.get() }
}
