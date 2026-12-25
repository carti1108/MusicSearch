import RIBs
import SharedFeatureArchiveInterface

public final class ArchiveBuilder: Builder<any ArchiveDependency>, ArchiveBuildable {
    private let viewFactory: any ArchiveViewFactory

    public init(dependency: any ArchiveDependency, viewFactory: any ArchiveViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any ArchiveListener) -> any ArchiveRouting {
        let view = viewFactory.makeArchiveView()
        let interactor = ArchiveInteractor(
            presenter: view,
            fetchArchiveOverviewUseCase: dependency.fetchArchiveOverviewUseCase,
            deleteArchiveItemUseCase: dependency.deleteArchiveItemUseCase,
            fetchArchiveDisplayModeUseCase: dependency.fetchArchiveDisplayModeUseCase,
            saveArchiveDisplayModeUseCase: dependency.saveArchiveDisplayModeUseCase,
            fetchChecklistUseCase: dependency.fetchChecklistUseCase,
            fetchCrateUseCase: dependency.fetchCrateUseCase,
            musicAppPreference: dependency.musicAppPreference,
            listener: listener
        )
        return ArchiveRouter(interactor: interactor, viewController: view)
    }
}
