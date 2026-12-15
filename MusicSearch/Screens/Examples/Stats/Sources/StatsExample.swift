import IOSScreens
import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureStats
import SharedFeatureStatsInterface
import SharedFeatureStatsTesting
import SharedPresentationTesting
import UIKit

@MainActor
func makeExampleRootViewController() -> UIViewController {
    StatsExample().makeRoot()
}

private let sampleItems: [ArchiveItem] = [
    makeItem(id: "1", title: "Alison", artist: "Slowdive", genreIDs: ["shoegaze"], listenDate: utc(2026, 1, 1)),
    makeItem(id: "2", title: "Souvlaki", artist: "Slowdive", genreIDs: ["shoegaze"], listenDate: utc(2026, 2, 1)),
    makeItem(id: "3", title: "When the Sun Hits", artist: "Slowdive", genreIDs: ["shoegaze"], listenDate: utc(2026, 3, 1)),
    makeItem(id: "4", title: "Vapour Trail", artist: "Ride", genreIDs: ["shoegaze"], listenDate: utc(2026, 4, 1)),
    makeItem(id: "5", title: "Collab", artist: "Ride feat. Lush", genreIDs: ["dream-pop"], listenDate: utc(2026, 5, 1)),
    makeItem(id: "6", title: "Sweetness and Light", artist: "Lush", genreIDs: ["dream-pop"], listenDate: utc(2026, 6, 1)),
    makeItem(id: "7", title: "Only Shallow", artist: "My Bloody Valentine", genreIDs: ["shoegaze"], listenDate: utc(2026, 7, 1)),
]

/// 통계 탭만 띄운다(ARC-024). 기록은 메모리 대역이다.
@MainActor
final class StatsExample: StatsListener {
    private let parent = TestParentRouter()
    private var stats: (any ViewableRouting)?
    private weak var menu: ExampleMenuViewController?

    func makeRoot() -> UIViewController {
        let menu = ExampleMenuViewController(title: "통계", items: [
            .init(title: "열기 · 여러 아티스트") { self.open(items: sampleItems) },
            .init(title: "열기 · 아티스트 1명") { self.open(items: Array(sampleItems.prefix(3))) },
            .init(title: "열기 · 빈 기록") { self.open(items: []) },
        ])
        self.menu = menu
        return UINavigationController(rootViewController: menu)
    }

    func didSelectArtistFolder(_ folder: FolderItem) {
        menu?.log("아티스트 · \(folder.title) (\(folder.subtitle))")
    }

    func didTapGoToArchive() {
        menu?.log("아카이브로 이동")
    }

    private func open(items: [ArchiveItem]) {
        if let stats { parent.detach(stats) }
        let dependency = FakeStatsDependency(
            fetchArtistStatsUseCase: FetchArtistStatsUseCaseImpl(repository: InMemoryArchiveRepository(items: items))
        )
        let router = StatsBuilder(dependency: dependency, viewFactory: IOSViewFactory()).build(listener: self)
        parent.attach(router)
        menu?.navigationController?.pushViewController(router.viewControllable.uiviewController, animated: true)
        stats = router
    }
}
