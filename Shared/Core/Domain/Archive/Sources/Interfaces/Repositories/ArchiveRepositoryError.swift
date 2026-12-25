public enum ArchiveRepositoryError: Error, Equatable, Sendable {
    case itemNotFound(ArchiveItemID)
    case duplicateID(ArchiveItemID)
    /// 저장소가 받지 않는 ID다(ARC-003).
    case invalidID(ArchiveItemID)
    /// 저장소를 읽거나 쓰지 못했다.
    case storageFailed
}
