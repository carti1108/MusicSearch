/// 크레이트 저장소(DIG-004). 크레이트는 하나뿐이다. 저장 엔진의 오류는 `CrateRepositoryError`로만 나온다.
/// 같은 곡 검사는 하지 않는다. 담기 유스케이스가 한다.
public protocol CrateRepository: Sendable {
    /// 순서는 정하지 않는다.
    func fetchItems() async throws(CrateRepositoryError) -> [CrateItem]
    /// 같은 ID가 이미 있으면 `duplicateID`.
    func add(_ item: CrateItem) async throws(CrateRepositoryError)
    /// 없는 ID면 `itemNotFound`.
    func remove(id: CrateItemID) async throws(CrateRepositoryError)
}

public enum CrateRepositoryError: Error, Equatable, Sendable {
    case itemNotFound(CrateItemID)
    case duplicateID(CrateItemID)
    /// 저장소가 받지 않는 ID다.
    case invalidID(CrateItemID)
    /// 저장소를 읽거나 쓰지 못했다.
    case storageFailed
}
