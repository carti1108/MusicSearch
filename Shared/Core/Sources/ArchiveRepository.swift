/// 아카이브 저장소 포트. 구현은 플랫폼이 한다(iOS는 SwiftData, #43).
public protocol ArchiveRepository: Sendable {
    func fetchItems() async throws -> [ArchiveItem]
    /// 같은 ID가 이미 있으면 `ArchiveRepositoryError.duplicateID`.
    func add(_ item: ArchiveItem) async throws
    /// 없는 ID면 `ArchiveRepositoryError.itemNotFound`.
    func update(_ item: ArchiveItem) async throws
    /// 없는 ID면 `ArchiveRepositoryError.itemNotFound`.
    func delete(id: ArchiveItemID) async throws
}

public enum ArchiveRepositoryError: Error, Equatable, Sendable {
    case itemNotFound(ArchiveItemID)
    case duplicateID(ArchiveItemID)
}
