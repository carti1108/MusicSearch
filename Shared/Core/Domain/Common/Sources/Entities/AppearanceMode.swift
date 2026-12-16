/// 앱 화면 모드(SET-003).
public enum AppearanceMode: String, Hashable, Sendable, CaseIterable {
    /// 기기 설정을 따른다. 기본값.
    case system
    case light
    case dark
}
