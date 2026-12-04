public enum ArchiveRepositoryError: Error, Equatable, Sendable {
    case itemNotFound(ArchiveItemID)
    case duplicateID(ArchiveItemID)
}
