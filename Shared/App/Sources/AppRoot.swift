import RIBs

// 조립 모듈(ADR-0016). 피처 Impl을 아는 곳은 여기 하나다. 피처는 #41에서 붙인다.

/// 플랫폼 진입점. `start`/`stop`으로 RIB 트리를 시작하고 끝낸다.
@MainActor
public final class AppRoot<Factory: AppViewFactory> {
    private let router: RootRouter<Factory.RootView>

    public init(viewFactory: Factory) {
        router = RootRouter(interactor: RootInteractor(), viewController: viewFactory.makeRootView())
    }

    /// 루트 RIB이 활성 상태인지.
    public var isRunning: Bool { router.interactor.isActive }

    public func start(host: some ViewHost<Factory.RootView>) {
        router.launch(from: host)
    }

    /// 시작 전이거나 이미 끝났으면 아무 일도 하지 않는다.
    public func stop() { router.shutdown() }

    /// 처리했으면 `true`. `false`면 플랫폼이 기본 동작(앱 종료 등)을 한다.
    public func handleBackPress() -> Bool { router.handleBackPress() }
}
