import IOSScreens
import RIBs
import RIBsUIKit
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureArchiveFolderDetail
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderDetailTesting
import SharedPresentationTesting
import UIKit

@MainActor
func makeExampleRootViewController() -> UIViewController {
    ArchiveFolderDetailExample().makeRoot()
}

/// 폴더 상세 화면만 띄운다(ARC-007, ARC-011~014). 기록과 음악 앱은 메모리 대역이라 실제 플레이리스트를 만들지 않는다.
/// 하위 폴더는 그 위에 쌓고, 고른 기록은 메뉴의 마지막 이벤트로 보인다.
@MainActor
final class ArchiveFolderDetailExample: ArchiveFolderDetailListener {
    private typealias Samples = ArchiveFolderDetailExampleData

    private let parent = TestParentRouter()
    private var details: [any ArchiveFolderDetailRouting] = []
    private var builder: ArchiveFolderDetailBuilder?
    private var playlistService: FakeMusicPlaylistService?
    private weak var navigation: UINavigationController?
    private weak var menu: ExampleMenuViewController?

    func makeRoot() -> UIViewController {
        let menu = ExampleMenuViewController(title: "폴더 상세", items: [
            .init(title: "하위 폴더 · 연도 → 월 → 주차") { self.start(Samples.yearFolder) },
            .init(title: "기록 목록 · 내보내기 완료(한 곡 실패)") { self.start(Samples.genreFolder) },
            .init(title: "기록 목록 · 내보내는 중에 멈춤") {
                let service = FakeMusicPlaylistService()
                service.holdsAdds = true
                self.start(Samples.genreFolder, items: Samples.manyItems, playlistService: service)
            },
            .init(title: "기록 목록 · 플레이리스트 생성 실패") {
                let service = FakeMusicPlaylistService()
                service.createError = .playlistCreationFailed
                self.start(Samples.genreFolder, playlistService: service)
            },
            .init(title: "기록 목록 · Spotify 미연동") { self.start(Samples.genreFolder, isAuthorized: false) },
            .init(title: "빈 폴더") { self.start(Samples.genreFolder, items: []) },
            .init(title: "시트 · 통계의 아티스트 폴더") { self.start(Samples.artistFolder, presentation: .sheet) },
        ])
        let navigation = UINavigationController(rootViewController: menu)
        // 실제 셸(RootViewController)과 같이 시스템 내비게이션 바와 뒤로 가기 제스처를 쓰지 않는다.
        navigation.setNavigationBarHidden(true, animated: false)
        navigation.interactivePopGestureRecognizer?.isEnabled = false
        self.menu = menu
        self.navigation = navigation
        return navigation
    }

    func didSelectFolder(_ folder: FolderItem) { open(folder, presentation: .stack) }
    func didSelectItem(_ item: ArchiveItem) { menu?.log("수정 · \(item.title)") }

    func didCloseFolderDetail() {
        guard let detail = details.popLast() else { return }
        parent.detach(detail)
        // 멈춰 둔 내보내기를 끝내야 취소된 작업이 정리된다.
        playlistService?.releaseAdds()
        let controller = detail.viewControllable.uiviewController
        if controller.presentingViewController != nil {
            controller.dismiss(animated: true)
        } else if navigation?.topViewController === controller {
            navigation?.popViewController(animated: true)
        }
    }

    /// 상황에 맞는 대역으로 새로 연다.
    private func start(
        _ folder: FolderItem,
        items: [ArchiveItem] = ArchiveFolderDetailExampleData.items,
        playlistService: FakeMusicPlaylistService = FakeMusicPlaylistService(),
        isAuthorized: Bool = true,
        presentation: ArchiveFolderDetailPresentation = .stack
    ) {
        guard details.isEmpty else { return }
        let check = StubCheckMusicAuthorizationUseCase(isAuthorized: isAuthorized)
        self.playlistService = playlistService
        builder = ArchiveFolderDetailBuilder(
            dependency: FakeArchiveFolderDetailDependency(
                fetchFolderContentsUseCase: FetchFolderContentsUseCaseImpl(
                    repository: InMemoryArchiveRepository(items: items), calendar: FixedOffsetArchiveCalendar(offsetSeconds: 0)
                ),
                exportPlaylistUseCase: ExportPlaylistUseCaseImpl(playlistService: playlistService),
                checkMusicAuthorizationUseCase: check,
                authorizeMusicUseCase: StubAuthorizeMusicUseCase(check: check),
                musicAppPreference: StubMusicAppPreference()
            ),
            viewFactory: IOSViewFactory()
        )
        open(folder, presentation: presentation)
    }

    private func open(_ folder: FolderItem, presentation: ArchiveFolderDetailPresentation) {
        guard let builder else { return }
        let router = builder.build(listener: self, folder: folder, presentation: presentation)
        parent.attach(router)
        details.append(router)
        let controller = router.viewControllable.uiviewController
        switch presentation {
        case .stack: navigation?.pushViewController(controller, animated: true)
        case .sheet: menu?.present(controller, animated: true)
        }
    }
}

@MainActor
private enum ArchiveFolderDetailExampleData {
    static let yearFolder = FolderItem(title: "2026년", subtitle: "", type: .listenYear(2026))
    static let genreFolder = FolderItem(title: "shoegaze", subtitle: "", type: .genre(id: "shoegaze"))
    static let artistFolder = FolderItem(title: "Slowdive", subtitle: "", type: .artist(key: ArtistName.key("Slowdive")))

    /// 음악 앱 ID가 없는 마지막 곡은 대역이 찾지 못해 실패로 센다(ARC-012).
    static let items = [
        song("alison", "Alison", listened: utc(2026, 12, 20), spotifyID: "alison"),
        song("souvlaki", "Souvlaki Space Station", listened: utc(2026, 12, 3), spotifyID: "souvlaki"),
        song("dagger", "Dagger", listened: utc(2026, 3, 14), spotifyID: nil),
    ]

    /// 100곡을 넘겨, 첫 묶음을 더하는 동안의 진행 건수를 보인다.
    static let manyItems = (1...150).map { number in
        song("song-\(number)", "Song \(number)", listened: utc(2026, 5, 1), spotifyID: "song-\(number)")
    }

    private static func song(_ id: String, _ title: String, listened: Timestamp, spotifyID: String?) -> ArchiveItem {
        makeItem(
            id: id, title: title, artist: "Slowdive", genreIDs: ["shoegaze"], rating: 4, listenDate: listened,
            platformIDs: spotifyID.map { ["spotify": $0] } ?? [:]
        )
    }
}
