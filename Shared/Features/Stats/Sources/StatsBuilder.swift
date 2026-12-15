import RIBs
import SharedFeatureStatsInterface

public final class StatsBuilder: Builder<any StatsDependency>, StatsBuildable {
    private let viewFactory: any StatsViewFactory

    public init(dependency: any StatsDependency, viewFactory: any StatsViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any StatsListener) -> any StatsRouting {
        let view = viewFactory.makeStatsView()
        let interactor = StatsInteractor(presenter: view, dependency: dependency, listener: listener)
        return StatsRouter(interactor: interactor, viewController: view)
    }
}
