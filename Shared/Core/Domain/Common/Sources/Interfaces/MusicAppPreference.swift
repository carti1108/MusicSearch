/// 사용자가 고른 음악 앱(SET-002). 플랫폼이 구현한다.
@MainActor
public protocol MusicAppPreference: AnyObject {
    var selectedApp: MusicApp { get }
    /// 기기에만 저장한다(SET-002).
    func select(_ app: MusicApp)
}
