import IOSScreens
import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureMyChecklist
import SharedFeatureMyChecklistInterface
import SharedFeatureMyChecklistTesting
import SharedPresentationTesting
import UIKit

@MainActor
func makeExampleRootViewController() -> UIViewController {
    MyChecklistExample().makeRoot()
}

/// 내 체크리스트 시트만 띄운다(ARC-022). 저장은 메모리 대역이라 앱을 다시 켜면 처음 목록으로 돌아간다.
@MainActor
final class MyChecklistExample: MyChecklistListener {
    private let parent = TestParentRouter()
    private let preference = StubChecklistPreference()
    private var checklist: (any ViewableRouting)?
    private weak var menu: ExampleMenuViewController?

    func makeRoot() -> UIViewController {
        let menu = ExampleMenuViewController(title: "내 체크리스트", items: [
            .init(title: "열기 · 지금 저장된 목록") { self.open() },
            .init(title: "열기 · 처음 목록(인트로·1분까지·끝까지)") { self.open(resetTo: .standard) },
            .init(title: "열기 · 빈 목록") { self.open(resetTo: Checklist(items: [])) },
        ])
        self.menu = menu
        return UINavigationController(rootViewController: menu)
    }

    func didCloseMyChecklist() {
        guard let checklist else { return }
        self.checklist = nil
        parent.detach(checklist)
        let controller = checklist.viewControllable.uiviewController
        if controller.presentingViewController != nil { controller.dismiss(animated: true) }
        let names = preference.storedChecklist?.items.map(\.name) ?? Checklist.standard.items.map(\.name)
        menu?.log("닫음 · \(names.joined(separator: ", "))")
    }

    private func open(resetTo initial: Checklist? = nil) {
        guard checklist == nil, let menu else { return }
        if let initial { preference.store(initial) }
        let dependency = FakeMyChecklistDependency(
            fetchChecklistUseCase: FetchChecklistUseCaseImpl(preference: preference),
            saveChecklistUseCase: SaveChecklistUseCaseImpl(preference: preference),
            archiveItemIDGenerator: SequentialArchiveItemIDGenerator()
        )
        let router = MyChecklistBuilder(dependency: dependency, viewFactory: IOSViewFactory()).build(listener: self)
        parent.attach(router)
        let controller = router.viewControllable.uiviewController
        controller.sheetPresentationController?.prefersGrabberVisible = true
        menu.present(controller, animated: true)
        checklist = router
    }
}
