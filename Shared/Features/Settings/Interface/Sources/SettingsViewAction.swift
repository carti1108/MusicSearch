import SharedCommonDomain

public enum SettingsViewAction: Equatable, Sendable {
    case appeared
    case musicAppSelected(MusicApp)
    case connectTapped
    case disconnectTapped
}
