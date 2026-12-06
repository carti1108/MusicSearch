import SharedArchiveDomain

public struct SuggestBody: Decodable, Sendable {
    public struct Suggestion: Decodable, Sendable {
        public let id: String
        public let displayName: String
        public let categoryId: String

        var domain: GenreSuggestion {
            GenreSuggestion(id: id, displayName: displayName, categoryId: categoryId)
        }
    }

    public let suggestedGenres: [Suggestion]
}
