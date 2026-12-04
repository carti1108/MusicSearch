import SharedArchiveDomain

struct SuggestBody: Decodable {
    struct Suggestion: Decodable {
        let id: String
        let displayName: String
        let categoryId: String

        var domain: GenreSuggestion {
            GenreSuggestion(id: id, displayName: displayName, categoryId: categoryId)
        }
    }

    let suggestedGenres: [Suggestion]
}
