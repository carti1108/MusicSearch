/// 사용자가 고른 화면 모드(SET-003). 플랫폼이 저장하고 앱 전체에 적용한다.
@MainActor
public protocol AppearancePreference: AnyObject {
    var mode: AppearanceMode { get }
    /// 기기에만 저장하고 바로 적용한다(SET-003).
    func select(_ mode: AppearanceMode)
}
