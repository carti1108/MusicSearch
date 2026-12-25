import RIBs
import SharedFeatureDiggingInterface
import SharedSearchDomain

public final class DiggingBuilder: Builder<any DiggingDependency>, DiggingBuildable {
    private let viewFactory: any DiggingViewFactory
    private let shuffle: @MainActor ([CatalogAlbum]) -> [CatalogAlbum]

    /// - Parameter shuffle: 발매를 섞는 방법(DIG-003-D). 테스트가 순서를 정하려고 바꾼다.
    public init(
        dependency: any DiggingDependency,
        viewFactory: any DiggingViewFactory,
        shuffle: @escaping @MainActor ([CatalogAlbum]) -> [CatalogAlbum] = { $0.shuffled() }
    ) {
        self.viewFactory = viewFactory
        self.shuffle = shuffle
        super.init(dependency: dependency)
    }

    public func build(listener: any DiggingListener, origin: DiggingOrigin) -> any DiggingRouting {
        let view = viewFactory.makeDiggingView()
        let interactor = DiggingInteractor(
            presenter: view, origin: origin, dependency: dependency, shuffle: shuffle, listener: listener
        )
        return DiggingRouter(interactor: interactor, viewController: view)
    }
}
