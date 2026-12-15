@MainActor
public protocol SettingsListener: AnyObject {
    /// 내 체크리스트(ARC-022)를 연다.
    func didTapMyChecklist()
}
