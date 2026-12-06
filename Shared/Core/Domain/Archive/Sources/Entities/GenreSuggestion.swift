public struct GenreSuggestion: Equatable, Identifiable, Sendable {
    public let id: String
    public let displayName: String
    public let categoryId: String

    public init(id: String, displayName: String, categoryId: String) {
        self.id = id
        self.displayName = displayName
        self.categoryId = categoryId
    }
}
