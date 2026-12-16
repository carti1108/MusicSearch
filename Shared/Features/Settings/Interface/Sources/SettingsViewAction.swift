import SharedCommonDomain

public enum SettingsViewAction: Equatable, Sendable {
    case appeared
    case musicAppSelected(MusicApp)
    /// 화면 모드를 골랐다(SET-003).
    case appearanceSelected(AppearanceMode)
    case connectTapped
    case disconnectTapped
    /// 내 체크리스트(ARC-022)를 연다.
    case checklistTapped
}
