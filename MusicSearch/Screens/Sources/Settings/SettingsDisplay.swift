import SharedCommonDomain
import SharedFeatureSettingsInterface

/// 설정 화면 글자(SET-001, SET-002).
enum SettingsDisplay {
    static func name(of app: MusicApp) -> String { MusicAppDisplay.name(of: app) }

    /// 화면 모드 선택지(SET-003).
    static func name(of mode: AppearanceMode) -> String {
        switch mode {
        case .system: "시스템 설정"
        case .light: "라이트"
        case .dark: "다크"
        }
    }

    /// 연결된 계정 줄의 큰 글자. 닉네임이 없으면 '연결됨'.
    static func accountTitle(_ account: SettingsAccount) -> String? {
        guard case .connected(let name) = account else { return nil }
        return name ?? connected
    }

    /// 닉네임 옆 작은 글자. 닉네임이 없으면 큰 글자가 이미 '연결됨'이라 쓰지 않는다.
    static func accountStatus(_ account: SettingsAccount) -> String? {
        guard case .connected(let name?) = account, !name.isEmpty else { return nil }
        return connected
    }

    private static let connected = "연결됨"
}
