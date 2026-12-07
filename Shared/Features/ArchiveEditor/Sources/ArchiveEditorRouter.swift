import RIBs
import SharedFeatureArchiveEditorInterface

/// 기록 화면은 자식 화면을 두지 않는다. 검색은 Root가 기록 화면보다 먼저 연다.
final class ArchiveEditorRouter: ViewableRouter<ArchiveEditorInteractor, any ArchiveEditorViewContract> {
    override init(interactor: ArchiveEditorInteractor, viewController: any ArchiveEditorViewContract) {
        super.init(interactor: interactor, viewController: viewController)
    }
}
