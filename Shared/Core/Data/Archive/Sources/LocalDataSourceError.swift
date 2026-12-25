/// 기기 저장소 호출 실패. 구현은 저장 엔진의 오류(iOS는 SwiftData)를 이 타입으로 바꿔 던진다.
/// ID는 호출한 쪽이 넘긴 글자 그대로다.
public enum LocalDataSourceError: Error, Equatable, Sendable {
    case recordNotFound(String)
    case duplicateID(String)
    /// 저장소가 쓰는 ID 형식이 아니다. iOS 저장소의 ID는 UUID다(ARC-003).
    case invalidID(String)
    /// 저장소를 읽거나 쓰지 못했다.
    case storageFailed
}
