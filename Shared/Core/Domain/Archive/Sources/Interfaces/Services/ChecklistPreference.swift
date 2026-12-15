/// 내 체크리스트를 기기에 저장한다(ARC-022). 플랫폼이 구현한다.
@MainActor
public protocol ChecklistPreference: AnyObject {
    /// 저장된 목록이 없거나 읽을 수 없으면 `nil`.
    var storedChecklist: Checklist? { get }
    func store(_ checklist: Checklist)
}
