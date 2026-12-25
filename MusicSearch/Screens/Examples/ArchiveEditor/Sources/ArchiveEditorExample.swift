import IOSScreens
import RIBs
import RIBsUIKit
import SharedArchiveDomain
import SharedFeatureArchiveEditor
import SharedFeatureArchiveEditorInterface
import SharedPresentationTesting
import UIKit

@MainActor
func makeExampleRootViewController() -> UIViewController {
    ArchiveEditorExample().makeMenu()
}

/// 기록 시트만 띄운다. 실제 앱처럼 손잡이 있는 시트로 올리고, 닫기·저장은 리스너가 받아 내린다.
@MainActor
final class ArchiveEditorExample: ArchiveEditorListener {
    private let parent = TestParentRouter()
    private let builder = ArchiveEditorBuilder(
        dependency: ArchiveEditorExampleData.makeDependency(),
        viewFactory: IOSViewFactory()
    )
    private var editor: (any ViewableRouting)?
    private weak var menu: ExampleMenuViewController?

    func makeMenu() -> UIViewController {
        let menu = ExampleMenuViewController(title: "기록 시트", items: [
            .init(title: "새 기록") { self.open(.new) },
            .init(title: "검색에서 고른 곡") { self.open(.searchedTrack(ArchiveEditorExampleData.searchedTrack)) },
            .init(title: "검색에서 고른 앨범") { self.open(.searchedAlbum(ArchiveEditorExampleData.searchedAlbum)) },
            .init(title: "저장된 기록 수정") { self.open(.edit(ArchiveEditorExampleData.savedItem)) },
            .init(title: "크레이트에서 고른 곡") { self.open(.crateItem(ArchiveEditorExampleData.crateItem)) },
            .init(title: "듣기 앱: Spotify") { ArchiveEditorExampleData.musicApps.select(.spotify) },
            .init(title: "듣기 앱: Apple Music") { ArchiveEditorExampleData.musicApps.select(.appleMusic) },
        ])
        self.menu = menu
        return menu
    }

    func didSaveArchiveItem(_ item: ArchiveItem) {
        closeEditor(log: "저장 · \(item.title)")
    }

    func didCloseArchiveEditor() {
        closeEditor(log: "닫기")
    }

    func didDeleteArchiveItem(_ id: ArchiveItemID) {
        closeEditor(log: "삭제 · \(id.rawValue)")
    }

    func didRequestDigging(from item: ArchiveItem) {
        closeEditor(log: "여기서 디깅 · \(item.title)")
    }

    private func open(_ start: ArchiveEditorStart) {
        guard editor == nil, let menu else { return }
        let router = builder.build(listener: self, start: start)
        parent.attach(router)
        let controller = router.viewControllable.uiviewController
        controller.sheetPresentationController?.prefersGrabberVisible = true
        menu.present(controller, animated: true)
        editor = router
    }

    private func closeEditor(log message: String) {
        guard let editor else { return }
        self.editor = nil
        parent.detach(editor)
        let controller = editor.viewControllable.uiviewController
        // 쓸어내려 이미 내려간 시트는 다시 내리지 않는다.
        if controller.presentingViewController != nil {
            controller.dismiss(animated: true)
        }
        menu?.log(message)
    }
}
