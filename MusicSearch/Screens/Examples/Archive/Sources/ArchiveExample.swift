import IOSScreens
import RIBs
import RIBsUIKit
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureArchive
import SharedFeatureArchiveInterface
import SharedFeatureArchiveTesting
import SharedPresentationTesting
import UIKit

/// 앱이 살아 있는 동안 RIB 부모와 리스너를 붙들어 둔다.
@MainActor private let example = ArchiveExample()

@MainActor
func makeExampleRootViewController() -> UIViewController {
    example.makeRoot()
}

/// 보기별로 아카이브 홈을 띄운다. 기록은 `ArchiveItem.mocks`, 저장소는 메모리다.
/// ＋·검색·폴더·크레이트·항목 탭은 메뉴의 마지막 이벤트로 보인다.
@MainActor
final class ArchiveExample: NSObject, ArchiveListener, UINavigationControllerDelegate {
    private let parent = TestParentRouter()
    private var archive: (any ArchiveRouting)?
    private var menu: ExampleMenuViewController?

    func makeRoot() -> UIViewController {
        let menu = ExampleMenuViewController(
            title: "아카이브",
            items: ArchiveDisplayMode.allCases.map { mode in
                ExampleMenuViewController.Item(title: mode.title) { [weak self] in self?.open(mode) }
            }
        )
        self.menu = menu
        let navigation = UINavigationController(rootViewController: menu)
        navigation.delegate = self
        return navigation
    }

    /// 고른 보기를 저장된 값으로 두고 연다. 보기마다 저장소를 새로 만들어, 앞에서 지운 기록이 남지 않게 한다.
    private func open(_ mode: ArchiveDisplayMode) {
        let repository = InMemoryArchiveRepository(items: ArchiveItem.mocks)
        let preference = StubArchiveDisplayPreference(storedMode: mode)
        let router = ArchiveBuilder(
            dependency: FakeArchiveDependency(
                fetchArchiveOverviewUseCase: FetchArchiveOverviewUseCaseImpl(repository: repository),
                deleteArchiveItemUseCase: DeleteArchiveItemUseCaseImpl(repository: repository),
                fetchArchiveDisplayModeUseCase: FetchArchiveDisplayModeUseCaseImpl(preference: preference),
                saveArchiveDisplayModeUseCase: SaveArchiveDisplayModeUseCaseImpl(preference: preference),
                fetchChecklistUseCase: FetchChecklistUseCaseImpl(preference: StubChecklistPreference()),
                fetchCrateUseCase: FetchCrateUseCaseImpl(
                    crateRepository: InMemoryCrateRepository(items: ["c1", "c2", "c3"].map { makeCrateItem(id: $0) }),
                    archiveRepository: repository
                ),
                musicAppPreference: StubMusicAppPreference()
            ),
            viewFactory: IOSViewFactory()
        ).build(listener: self)
        parent.attach(router)
        archive = router
        menu?.navigationController?.pushViewController(router.viewControllable.uiviewController, animated: true)
    }

    /// 메뉴로 돌아오면 띄웠던 아카이브 RIB을 뗀다.
    nonisolated func navigationController(
        _ navigationController: UINavigationController,
        didShow viewController: UIViewController,
        animated: Bool
    ) {
        MainActor.assumeIsolated {
            guard viewController === menu, let archive else { return }
            parent.detach(archive)
            self.archive = nil
        }
    }

    func didTapAdd() { menu?.log("＋ 기록 추가") }
    func didTapSearch() { menu?.log("보관함 검색") }
    func didTapFolders() { menu?.log("스마트 폴더") }
    func didRequestCrate() { menu?.log("크레이트 열기") }
    func didSelectItem(_ item: ArchiveItem) { menu?.log("수정 · \(item.title)") }
}
