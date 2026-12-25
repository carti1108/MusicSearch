import RIBs
import SharedFeatureCrateInterface

public final class CrateBuilder: Builder<any CrateDependency>, CrateBuildable {
    private let viewFactory: any CrateViewFactory

    public init(dependency: any CrateDependency, viewFactory: any CrateViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any CrateListener) -> any CrateRouting {
        let view = viewFactory.makeCrateView()
        let interactor = CrateInteractor(presenter: view, dependency: dependency, listener: listener)
        return CrateRouter(interactor: interactor, viewController: view)
    }
}
