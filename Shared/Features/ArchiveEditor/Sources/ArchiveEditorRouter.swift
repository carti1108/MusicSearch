import RIBs
import SharedFeatureArchiveEditorInterface
import SharedFeatureSearchInterface

@MainActor
protocol ArchiveEditorRouting: AnyObject {
    func routeToSearch()
    func routeAwayFromSearch()
}

/// 곡·앨범 검색 화면을 `search` 슬롯에 붙이고 뗀다.
final class ArchiveEditorRouter: ViewableRouter<ArchiveEditorInteractor, any ArchiveEditorViewContract>, ArchiveEditorRouting {
    private let searchBuilder: any SearchBuildable
    private var search: (any ViewableRouting)?

    init(interactor: ArchiveEditorInteractor, viewController: any ArchiveEditorViewContract, searchBuilder: any SearchBuildable) {
        self.searchBuilder = searchBuilder
        super.init(interactor: interactor, viewController: viewController)
        interactor.router = self
    }

    func routeToSearch() {
        guard search == nil else { return }
        let child = searchBuilder.build(listener: interactor)
        attachChild(child)
        viewController.show(child.viewControllable, in: .search)
        search = child
    }

    /// 사용자가 제스처로 이미 닫은 뒤에도 부른다. `hide`는 없는 화면이면 아무 일도 하지 않는다.
    func routeAwayFromSearch() {
        guard let child = search else { return }
        detachChild(child)
        viewController.hide(child.viewControllable)
        search = nil
    }
}
