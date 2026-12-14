import SharedCommonDomain

/// Spotify 계정 연결 상태(SET-001).
public enum SettingsAccount: Equatable, Sendable {
    case disconnected
    /// 연결 중. 버튼을 막는다.
    case connecting
    /// 닉네임을 못 받았거나 비어 있으면 nil이고 '연결됨'만 보인다.
    case connected(name: String?)
}

public struct SettingsViewState: Equatable, Sendable {
    /// 곡을 열 음악 앱(SET-002).
    public var selectedApp: MusicApp
    public var account: SettingsAccount

    public init(selectedApp: MusicApp = .spotify, account: SettingsAccount = .disconnected) {
        self.selectedApp = selectedApp
        self.account = account
    }
}
