import RIBs
import SharedArchiveDomain
import SharedFeatureArchiveEditorInterface

public final class ArchiveEditorBuilder: Builder<any ArchiveEditorDependency>, ArchiveEditorBuildable {
    private let viewFactory: any ArchiveEditorViewFactory

    public init(dependency: any ArchiveEditorDependency, viewFactory: any ArchiveEditorViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any ArchiveEditorListener, editing: ArchiveItem?) -> any ViewableRouting {
        let view = viewFactory.makeArchiveEditorView()
        let interactor = ArchiveEditorInteractor(presenter: view, editing: editing, dependency: dependency, listener: listener)
        return ArchiveEditorRouter(interactor: interactor, viewController: view, searchBuilder: dependency.searchBuilder)
    }
}
