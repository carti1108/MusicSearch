/// 아카이브 저장소. 저장 엔진의 오류는 `ArchiveRepositoryError`로만 나온다.
public protocol ArchiveRepository: Sendable {
    func fetchItems() async throws(ArchiveRepositoryError) -> [ArchiveItem]
    /// 같은 ID가 이미 있으면 `duplicateID`.
    func add(_ item: ArchiveItem) async throws(ArchiveRepositoryError)
    /// 없는 ID면 `itemNotFound`.
    func update(_ item: ArchiveItem) async throws(ArchiveRepositoryError)
    /// 없는 ID면 `itemNotFound`.
    func delete(id: ArchiveItemID) async throws(ArchiveRepositoryError)
}
