import RIBs
import SharedArchiveDomain
import SharedFeatureArchiveFolderDetailInterface

public final class ArchiveFolderDetailBuilder: Builder<any ArchiveFolderDetailDependency>, ArchiveFolderDetailBuildable {
    private let viewFactory: any ArchiveFolderDetailViewFactory

    public init(dependency: any ArchiveFolderDetailDependency, viewFactory: any ArchiveFolderDetailViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(
        listener: any ArchiveFolderDetailListener,
        folder: FolderItem,
        presentation: ArchiveFolderDetailPresentation
    ) -> any ArchiveFolderDetailRouting {
        let view = viewFactory.makeArchiveFolderDetailView(presentation: presentation)
        let interactor = ArchiveFolderDetailInteractor(
            presenter: view,
            folder: folder,
            dependency: dependency,
            listener: listener
        )
        return ArchiveFolderDetailRouter(interactor: interactor, viewController: view)
    }
}
