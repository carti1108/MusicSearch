import IOSScreens
import RIBs
import RIBsUIKit
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureArchiveFolder
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveFolderTesting
import SharedPresentationTesting
import UIKit

@MainActor
func makeExampleRootViewController() -> UIViewController {
    ArchiveFolderExample().makeRoot()
}

/// 스마트 폴더 화면만 띄운다(ARC-006). 기록은 메모리 대역이고, 고른 폴더는 메뉴의 마지막 이벤트로 보인다.
@MainActor
final class ArchiveFolderExample: ArchiveFolderListener {
    private let parent = TestParentRouter()
    private var folders: (any ArchiveFolderRouting)?
    private weak var navigation: UINavigationController?
    private weak var menu: ExampleMenuViewController?

    func makeRoot() -> UIViewController {
        let menu = ExampleMenuViewController(title: "스마트 폴더", items: [
            .init(title: "폴더 열기 · 기록 있음") { self.open(ArchiveFolderExampleData.items) },
            .init(title: "폴더 열기 · 기록 0건") { self.open([]) },
        ])
        let navigation = UINavigationController(rootViewController: menu)
        // 실제 셸(RootViewController)과 같이 시스템 내비게이션 바와 뒤로 가기 제스처를 쓰지 않는다.
        navigation.setNavigationBarHidden(true, animated: false)
        navigation.interactivePopGestureRecognizer?.isEnabled = false
        self.menu = menu
        self.navigation = navigation
        return navigation
    }

    func didSelectFolder(_ folder: FolderItem) { close(log: "폴더 · \(folder.title) (\(folder.subtitle))") }
    func didCloseFolders() { close(log: "뒤로") }

    private func open(_ items: [ArchiveItem]) {
        guard folders == nil, let navigation else { return }
        let builder = ArchiveFolderBuilder(
            dependency: FakeArchiveFolderDependency(
                fetchSmartFoldersUseCase: FetchSmartFoldersUseCaseImpl(
                    repository: InMemoryArchiveRepository(items: items), calendar: FixedOffsetArchiveCalendar(offsetSeconds: 0)
                )
            ),
            viewFactory: IOSViewFactory()
        )
        let router = builder.build(listener: self)
        parent.attach(router)
        navigation.pushViewController(router.viewControllable.uiviewController, animated: true)
        folders = router
    }

    private func close(log message: String) {
        guard let folders else { return }
        self.folders = nil
        parent.detach(folders)
        navigation?.popViewController(animated: true)
        menu?.log(message)
    }
}

@MainActor
private enum ArchiveFolderExampleData {
    /// `ArchiveItem.mocks`에는 발매일과 태그가 없어, 발매연도·태그 탭에 보일 기록을 더한다.
    static let items = ArchiveItem.mocks + [
        makeItem(
            id: "alison", title: "Alison", artist: "Slowdive", genreIDs: ["shoegaze"], tags: ["#새벽", "#드라이브"], rating: 5,
            listenDate: utc(2026, 12, 20), releaseDate: utc(1993, 5, 17)
        ),
        makeItem(
            id: "teardrop", title: "Teardrop", artist: "Massive Attack", genreIDs: ["trip-hop"], tags: ["#새벽"], rating: 4,
            listenDate: utc(2025, 11, 2), releaseDate: utc(1998, 4, 27)
        ),
    ]
}
