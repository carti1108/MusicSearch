import RIBs
import SharedFeatureArchiveFolderInterface

public final class ArchiveFolderBuilder: Builder<any ArchiveFolderDependency>, ArchiveFolderBuildable {
    private let viewFactory: any ArchiveFolderViewFactory

    public init(dependency: any ArchiveFolderDependency, viewFactory: any ArchiveFolderViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any ArchiveFolderListener) -> any ArchiveFolderRouting {
        let view = viewFactory.makeArchiveFolderView()
        let interactor = ArchiveFolderInteractor(
            presenter: view,
            fetchSmartFoldersUseCase: dependency.fetchSmartFoldersUseCase,
            listener: listener
        )
        return ArchiveFolderRouter(interactor: interactor, viewController: view)
    }
}
