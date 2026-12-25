/// 크레이트에 담은 곡을 담는 기기 저장소(DIG-004). 구현은 플랫폼이 한다(iOS는 SwiftData).
public protocol CrateLocalDataSource: Sendable {
    /// 순서는 정하지 않는다.
    func fetchItems() async throws(LocalDataSourceError) -> [CrateItemRecordDTO]
    /// 같은 ID가 이미 있으면 `duplicateID`.
    func add(_ item: CrateItemRecordDTO) async throws(LocalDataSourceError)
    /// 없는 ID면 `recordNotFound`.
    func remove(id: String) async throws(LocalDataSourceError)
}
