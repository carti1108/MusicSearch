public struct FolderItem: Hashable, Identifiable, Sendable {
    public let title: String
    public let subtitle: String
    public let type: FolderType

    public var id: FolderType { type }

    public init(title: String, subtitle: String, type: FolderType) {
        self.title = title
        self.subtitle = subtitle
        self.type = type
    }
}
