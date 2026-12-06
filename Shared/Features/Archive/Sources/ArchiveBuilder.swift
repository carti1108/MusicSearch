import RIBs
import SharedFeatureArchiveInterface

public final class ArchiveBuilder: Builder<any ArchiveDependency>, ArchiveBuildable {
    private let viewFactory: any ArchiveViewFactory

    public init(dependency: any ArchiveDependency, viewFactory: any ArchiveViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any ArchiveListener) -> any ViewableRouting {
        let view = viewFactory.makeArchiveView()
        let interactor = ArchiveInteractor(
            presenter: view,
            fetchArchiveOverviewUseCase: dependency.fetchArchiveOverviewUseCase,
            deleteArchiveItemUseCase: dependency.deleteArchiveItemUseCase,
            listener: listener
        )
        return ViewableRouter<ArchiveInteractor, any ArchiveViewContract>(interactor: interactor, viewController: view)
    }
}
