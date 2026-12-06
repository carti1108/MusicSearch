import SharedCommonDomain

@MainActor
public final class SuggestGenresUseCaseImpl: SuggestGenresUseCase {
    private let repository: any GenreSuggestionRepository

    public init(repository: any GenreSuggestionRepository) {
        self.repository = repository
    }

    public func execute(title: String, artist: String) async throws(BackendError) -> [GenreSuggestion] {
        try await repository.suggestGenres(title: title, artist: artist)
    }
}
