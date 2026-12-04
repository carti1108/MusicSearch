import RIBs

/// 플랫폼이 구현하는 앱 전체 뷰 팩토리. 피처가 붙으면 피처별 팩토리를 함께 따른다.
@MainActor
public protocol AppViewFactory {
    associatedtype RootView: RootViewControllable
    func makeRootView() -> RootView
}
