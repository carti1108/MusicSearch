public enum ExportError: Error, Equatable, Sendable {
    case unauthenticated
    case playlistCreationFailed
    case searchFailed
    case trackNotFound
    case unknown
}
