/// 사용자가 고른 음악 앱(SET-002). `apiValue`는 백엔드 `app` 파라미터 값이다.
public enum MusicApp: String, Hashable, Sendable, CaseIterable {
    case spotify
    case appleMusic = "apple-music"

    public var apiValue: String { rawValue }
}
