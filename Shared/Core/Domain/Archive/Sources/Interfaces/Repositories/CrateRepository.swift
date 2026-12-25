/// 크레이트 저장소 포트(DIG-004). 크레이트는 하나뿐이다. 구현은 플랫폼이 한다(iOS는 SwiftData).
/// 같은 곡 검사는 하지 않는다. 담기 유스케이스가 한다.
public protocol CrateRepository: Sendable {
    /// 순서는 정하지 않는다.
    func fetchItems() async throws -> [CrateItem]
    /// 같은 ID가 이미 있으면 `CrateRepositoryError.duplicateID`.
    func add(_ item: CrateItem) async throws
    /// 없는 ID면 `CrateRepositoryError.itemNotFound`.
    func remove(id: CrateItemID) async throws
}

public enum CrateRepositoryError: Error, Equatable, Sendable {
    case itemNotFound(CrateItemID)
    case duplicateID(CrateItemID)
}
