import RIBs
import SharedAppRoot
@testable import SharedArchiveData
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveEditorTesting
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderDetailTesting
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveFolderTesting
import SharedFeatureArchiveInterface
import SharedFeatureArchiveTesting
import SharedFeatureCrateInterface
import SharedFeatureCrateTesting
import SharedFeatureDiggingInterface
import SharedFeatureDiggingTesting
import SharedFeatureGenreMapInterface
import SharedFeatureGenreMapTesting
import SharedFeatureMusicRecognitionInterface
import SharedFeatureMusicRecognitionTesting
import SharedFeatureMyChecklistInterface
import SharedFeatureMyChecklistTesting
import SharedFeatureSearchInterface
import SharedFeatureSearchTesting
import SharedFeatureSettingsInterface
import SharedFeatureSettingsTesting
import SharedFeatureStatsInterface
import SharedFeatureStatsTesting
import SharedGenreMapDomain
import SharedGenreMapTesting
import SharedNetworkInfrastructure
import SharedNetworkTesting
import SharedSearchDomain
import SharedTimeTesting

/// 자리마다 놓인 화면과 고른 탭을 기록하는 가짜 루트 뷰. 같은 자리에 쌓인 순서를 지킨다.
@MainActor
final class FakeRootView: RootViewControllable {
    private(set) var shown: [(child: any ViewControllable, slot: RootSlot)] = []
    /// 뺀 순서.
    private(set) var hidden: [any ViewControllable] = []
    private(set) var visibleTab = RootTab.archive
    private(set) var dismissSheetsCount = 0
    private(set) var replaceCount = 0

    func show(_ child: any ViewControllable, in slot: RootSlot) { shown.append((child, slot)) }
    func hide(_ child: any ViewControllable) {
        hidden.append(child)
        guard let slot = shown.first(where: { $0.child === child })?.slot else { return }
        let siblings = children(in: slot)
        guard case .stack = slot, let index = siblings.firstIndex(where: { $0 === child }) else {
            shown.removeAll { $0.child === child }
            return
        }
        let removed = siblings[index...]
        shown.removeAll { item in removed.contains { $0 === item.child } }
    }
    func replace(_ old: any ViewControllable, with child: any ViewControllable, in tab: RootTab) {
        replaceCount += 1
        hide(old)
        show(child, in: .stack(tab))
    }
    func select(_ tab: RootTab) { visibleTab = tab }
    func dismissSheets() { dismissSheetsCount += 1 }

    func children(in slot: RootSlot) -> [any ViewControllable] { shown.filter { $0.slot == slot }.map(\.child) }
}

/// 화면별 가짜 팩토리를 묶은 앱 팩토리. 만든 가짜 뷰를 화면별로 꺼내 본다.
@MainActor
final class FakeAppViewFactory: AppViewFactory {
    let root = FakeRootView()
    let archive = FakeArchiveViewFactory()
    let folders = FakeArchiveFolderViewFactory()
    let folderDetails = FakeArchiveFolderDetailViewFactory()
    let editors = FakeArchiveEditorViewFactory()
    let searches = FakeSearchViewFactory()
    let genreMaps = FakeGenreMapViewFactory()
    let settings = FakeSettingsViewFactory()
    let checklists = FakeMyChecklistViewFactory()
    let stats = FakeStatsViewFactory()
    let musicRecognitions = FakeMusicRecognitionViewFactory()
    let diggings = FakeDiggingViewFactory()
    let crates = FakeCrateViewFactory()

    func makeRootView() -> FakeRootView { root }
    func makeArchiveView() -> any ArchiveViewContract { archive.makeArchiveView() }
    func makeArchiveFolderView() -> any ArchiveFolderViewContract { folders.makeArchiveFolderView() }
    func makeArchiveFolderDetailView(presentation: ArchiveFolderDetailPresentation) -> any ArchiveFolderDetailViewContract {
        folderDetails.makeArchiveFolderDetailView(presentation: presentation)
    }
    func makeArchiveEditorView() -> any ArchiveEditorViewContract { editors.makeArchiveEditorView() }
    func makeSearchView() -> any SearchViewContract { searches.makeSearchView() }
    func makeGenreMapView() -> any GenreMapViewContract { genreMaps.makeGenreMapView() }
    func makeSettingsView() -> any SettingsViewContract { settings.makeSettingsView() }
    func makeMyChecklistView() -> any MyChecklistViewContract { checklists.makeMyChecklistView() }
    func makeStatsView() -> any StatsViewContract { stats.makeStatsView() }
    func makeMusicRecognitionView() -> any MusicRecognitionViewContract { musicRecognitions.makeMusicRecognitionView() }
    func makeDiggingView() -> any DiggingViewContract { diggings.makeDiggingView() }
    func makeCrateView() -> any CrateViewContract { crates.makeCrateView() }
}

@MainActor
final class FakeHost: ViewHost {
    private(set) var shown: FakeRootView?
    func show(_ view: FakeRootView) { shown = view }
    func hide(_ view: FakeRootView) { if shown === view { shown = nil } }
}

private func node(_ id: String, _ name: String, parents: [String] = [], neighbors: [String] = []) -> GenreMapNode {
    GenreMapNode(id: id, displayName: name, categoryId: "rock", x: 0, y: 0, parentIds: parents, neighborIds: neighbors)
}

/// 백엔드가 닿지 않으면 장르 맵은 이 내장 노드로 그린다.
let bundledNodes = [node("shoegaze", "Shoegaze", neighbors: ["dream-pop"]), node("dream-pop", "Dream Pop")]

/// 백엔드 응답을 순서대로 정해 둔다. 다 쓰면 연결 실패다.
@MainActor
func makeEnvironment(
    items: [ArchiveItem] = [],
    backend: [Result<HTTPResponse, HTTPTransportError>] = [],
    iTunes: [Result<HTTPResponse, HTTPTransportError>] = [],
    crate: InMemoryCrateLocalDataSource = InMemoryCrateLocalDataSource(),
    playlistService: FakeMusicPlaylistService = FakeMusicPlaylistService(),
    musicRecognizer: (any MusicRecognizer)? = nil,
    sleeper: ManualSleeper = ManualSleeper()
) -> (environment: AppEnvironment, archive: InMemoryArchiveLocalDataSource) {
    let archive = InMemoryArchiveLocalDataSource(records: items.map(ArchiveItemRecordDTO.init))
    let check = StubCheckMusicAuthorizationUseCase(isAuthorized: true)
    let environment = AppEnvironment(
        archiveLocalDataSource: archive,
        crateLocalDataSource: crate,
        backendTransport: StubTransport(backend),
        iTunesTransport: StubTransport(iTunes),
        deviceRegion: "KR",
        genreMapCache: InMemoryGenreMapCache(),
        bundledGenreMapNodes: bundledNodes,
        musicAppPreference: StubMusicAppPreference(),
        appearancePreference: StubAppearancePreference(),
        archiveDisplayPreference: StubArchiveDisplayPreference(),
        checklistPreference: StubChecklistPreference(),
        archiveCalendar: FixedOffsetArchiveCalendar(offsetSeconds: 0, now: Timestamp(secondsSince1970: 1_000)),
        archiveItemIDGenerator: SequentialArchiveItemIDGenerator(),
        musicPlaylistService: playlistService,
        checkMusicAuthorizationUseCase: check,
        authorizeMusicUseCase: StubAuthorizeMusicUseCase(check: check),
        disconnectMusicUseCase: StubDisconnectMusicUseCase(check: check),
        fetchMusicAccountNameUseCase: StubFetchMusicAccountNameUseCase(),
        audioPreviewPlayer: FakeAudioPreviewPlayer(),
        musicRecognizer: musicRecognizer,
        sleeper: sleeper
    )
    return (environment, archive)
}
