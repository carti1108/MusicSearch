import RIBs
import SharedFeatureSearchInterface

/// 검색 화면을 띄우는 대신 받은 리스너를 기록하고 빈 Router를 돌려준다. 부모 화면 테스트에서 쓴다.
@MainActor
public final class FakeSearchBuilder: SearchBuildable {
    public private(set) var listeners: [any SearchListener] = []
    public private(set) var routers: [FakeSearchRouter] = []

    public init() {}

    public func build(listener: any SearchListener) -> any SearchRouting {
        listeners.append(listener)
        let router = FakeSearchRouter(interactor: Interactor(), viewController: FakeSearchViewControllable())
        routers.append(router)
        return router
    }
}

/// 새로 고친 횟수를 센다.
@MainActor
public final class FakeSearchRouter: ViewableRouter<Interactor, FakeSearchViewControllable>, SearchRouting {
    public private(set) var refreshCount = 0

    public func refresh() { refreshCount += 1 }
}

/// `FakeSearchBuilder`가 돌려주는 빈 화면.
@MainActor
public final class FakeSearchViewControllable: ViewControllable {
    public init() {}
}
