/// 아카이브 기록을 담는 기기 저장소. 구현은 플랫폼이 한다(iOS는 SwiftData, #43).
public protocol ArchiveLocalDataSource: Sendable {
    /// 들은 날이 최근인 순.
    func fetchItems() async throws(LocalDataSourceError) -> [ArchiveItemRecordDTO]
    /// 같은 ID가 이미 있으면 `duplicateID`.
    func add(_ item: ArchiveItemRecordDTO) async throws(LocalDataSourceError)
    /// 없는 ID면 `recordNotFound`.
    func update(_ item: ArchiveItemRecordDTO) async throws(LocalDataSourceError)
    /// 없는 ID면 `recordNotFound`.
    func delete(id: String) async throws(LocalDataSourceError)
}
