/// 고른 보기 방식을 기기에 저장한다(ARC-021). 플랫폼이 구현한다.
@MainActor
public protocol ArchiveDisplayPreference: AnyObject {
    /// 저장된 값이 없거나 읽을 수 없으면 `nil`.
    var storedMode: ArchiveDisplayMode? { get }
    func store(_ mode: ArchiveDisplayMode)
}
