import RIBs
import SharedFeatureSearchInterface

/// 검색 화면을 띄우는 대신 받은 리스너를 기록하고 빈 Router를 돌려준다. 부모 화면 테스트에서 쓴다.
@MainActor
public final class FakeSearchBuilder: SearchBuildable {
    public private(set) var listeners: [any SearchListener] = []
    public private(set) var routers: [ViewableRouter<Interactor, FakeSearchViewControllable>] = []

    public init() {}

    public func build(listener: any SearchListener) -> any ViewableRouting {
        listeners.append(listener)
        let router = ViewableRouter(interactor: Interactor(), viewController: FakeSearchViewControllable())
        routers.append(router)
        return router
    }
}

/// `FakeSearchBuilder`가 돌려주는 빈 화면.
@MainActor
public final class FakeSearchViewControllable: ViewControllable {
    public init() {}
}
