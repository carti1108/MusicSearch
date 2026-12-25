import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureCrate
import SharedFeatureCrateInterface
import SharedFeatureCrateTesting
import SharedPresentation
import SharedPresentationTesting
import SharedSearchDomain
import SharedSearchTesting
import SharedTimeTesting
import Testing

private let rutti = makeCrateItem(
    id: "c1", track: CrateTrack(title: "Rutti", artist: "Slowdive", albumTitle: "Pygmalion"), addedAt: utc(2026, 12, 1)
)
private let sometimes = makeCrateItem(
    id: "c2", track: CrateTrack(title: "Sometimes", artist: "my bloody valentine"), addedAt: utc(2026, 12, 2)
)
private let ruttiPreview = "https://p/rutti.m4a"

/// 크레이트 화면(DIG-004, COM-009).
@MainActor
final class CrateInteractorTests {
    private let crate = SwitchableCrateRepository(items: [rutti, sometimes])
    private let archive = InMemoryArchiveRepository(items: [makeItem(id: "a1", title: "Sometimes", artist: "my bloody valentine")])
    private let catalog = FakeMusicCatalog(tracks: .success([
        CatalogTrack(id: CatalogID(provider: "itunes", value: "201"), title: "Rutti", artist: "Slowdive", previewURL: ruttiPreview),
    ]))
    private let player = FakeAudioPreviewPlayer()
    private let views = FakeCrateViewFactory()
    private let listener = FakeCrateListener()
    private let parent = TestParentRouter()
    private var router: (any CrateRouting)?

    private var view: FakeCrateView { views.views[0] }
    private var state: CrateViewState { view.state! }
    private var entries: [CrateEntry]? {
        guard case .loaded(let entries) = state.content else { return nil }
        return entries
    }

    private func open() async {
        let dependency = FakeCrateDependency(
            fetchCrateUseCase: FetchCrateUseCaseImpl(crateRepository: crate, archiveRepository: archive),
            removeCrateItemUseCase: RemoveCrateItemUseCaseImpl(repository: crate),
            findPreviewURLUseCase: FindPreviewURLUseCaseImpl(catalog: catalog),
            audioPreviewPlayer: player
        )
        let router = CrateBuilder(dependency: dependency, viewFactory: views).build(listener: listener)
        parent.attach(router)
        self.router = router
        await runUntil { state.content != .loading }
    }

    private func send(_ action: CrateViewAction) async {
        view.onAction?(action)
        await runCurrent()
    }

    // MARK: - 목록

    @Test func 담은곡이있을때_화면을열면_최근에담은순으로기록된곡을알려보이는지() async {
        // given / when
        await open()

        // then
        #expect(entries == [CrateEntry(item: sometimes, isRecorded: true), CrateEntry(item: rutti, isRecorded: false)])
    }

    @Test func 크레이트가비었을때_화면을열면_빈목록을보이는지() async {
        // given
        await crate.replaceItems([])

        // when
        await open()

        // then
        #expect(entries == [])
    }

    @Test func 크레이트를읽지못할때_화면을열면_실패를보이는지() async {
        // given
        await crate.setFailing(true)

        // when
        await open()

        // then
        #expect(state.content == .failed)
    }

    @Test func 크레이트를읽지못했을때_다시시도를누르면_목록을보이는지() async {
        // given
        await crate.setFailing(true)
        await open()
        await crate.setFailing(false)

        // when
        await send(.retryTapped)
        await runUntil { entries != nil }

        // then
        #expect(entries?.map(\.id) == [sometimes.id, rutti.id])
    }

    @Test func 목록이보일때_다시읽지못하면_보이던목록을그대로두는지() async {
        // given
        await open()
        await crate.setFailing(true)

        // when
        router?.refresh()
        await crate.waitForFailure()
        await runCurrent()

        // then
        #expect(entries?.map(\.id) == [sometimes.id, rutti.id])
    }

    // MARK: - 빼기(DIG-004-C)

    @Test func 담은곡이보일때_빼기를누르면_목록과저장소에서빼는지() async throws {
        // given
        await open()

        // when
        await send(.removeTapped(id: rutti.id))
        await runUntil { listener.crateChangeCount > 0 }

        // then
        #expect(entries?.map(\.id) == [sometimes.id])
        #expect(try await crate.fetchItems() == [sometimes])
    }

    @Test func 담은곡이보일때_빼기를연달아누르면_실패로알리지않는지() async {
        // given
        await open()

        // when
        view.onAction?(.removeTapped(id: rutti.id))
        view.onAction?(.removeTapped(id: rutti.id))
        await runUntil { listener.crateChangeCount > 0 }
        await runCurrent()

        // then
        #expect(listener.crateChangeCount == 1)
        #expect(state.removeFailureCount == 0)
    }

    @Test func 크레이트에저장하지못할때_빼기를누르면_목록에남기고실패를알리는지() async {
        // given
        await open()
        await crate.setFailing(true)

        // when
        await send(.removeTapped(id: rutti.id))
        await runUntil { state.removeFailureCount > 0 }

        // then
        #expect(state.removeFailureCount == 1)
        #expect(entries?.count == 2)
    }

    // MARK: - 미리듣기(COM-009)

    @Test func 담은곡이보일때_미리듣기를누르면_곡을찾아재생하는지() async {
        // given
        await open()

        // when
        await send(.previewTapped(id: rutti.id))

        // then
        #expect(player.playedURLs == [ruttiPreview])
        #expect(state.preview == .playing(rutti.id, elapsed: 0))
    }

    @Test func 미리듣기를찾지못하는곡일때_미리듣기를누르면_지원하지않는다고알리는지() async {
        // given
        await open()

        // when
        await send(.previewTapped(id: sometimes.id))

        // then
        #expect(state.previewUnavailableCount == 1)
        #expect(state.preview == .idle)
    }

    @Test func 듣고있을때_그곡을빼면_재생을멈추는지() async {
        // given
        await open()
        await send(.previewTapped(id: rutti.id))

        // when
        await send(.removeTapped(id: rutti.id))
        await runUntil { listener.crateChangeCount > 0 }

        // then
        #expect(player.stopCount == 1)
        #expect(state.preview == .idle)
    }

    @Test func 듣고있을때_화면을닫으면_재생을멈추는지() async throws {
        // given
        await open()
        await send(.previewTapped(id: rutti.id))

        // when
        parent.detach(try #require(router))

        // then
        #expect(player.stopCount == 1)
    }

    // MARK: - 이동

    @Test func 듣고있을때_기록하기를누르면_재생을멈추고그곡의기록을요청하는지() async {
        // given
        await open()
        await send(.previewTapped(id: rutti.id))

        // when
        await send(.recordTapped(id: rutti.id))

        // then
        #expect(player.stopCount == 1)
        #expect(listener.recordingItems == [rutti])
    }

    @Test func 담은곡이보일때_여기서디깅을누르면_그곡에서디깅을요청하는지() async {
        // given
        await open()

        // when
        await send(.digTapped(id: rutti.id))

        // then
        #expect(listener.diggingItems == [rutti])
    }

    @Test func 화면이열려있을때_뒤로가기를누르면_닫힘을알리는지() async {
        // given
        await open()

        // when
        await send(.closeTapped)

        // then
        #expect(listener.closeCount == 1)
    }
}

/// 읽기·쓰기 실패를 켜고 끌 수 있는 크레이트.
private actor SwitchableCrateRepository: CrateRepository {
    private var items: [CrateItem]
    private var isFailing = false
    private var failureCount = 0

    init(items: [CrateItem]) { self.items = items }

    func setFailing(_ isFailing: Bool) { self.isFailing = isFailing }
    func replaceItems(_ items: [CrateItem]) { self.items = items }
    func waitForFailure() async {
        while failureCount == 0 { await Task.yield() }
    }

    func fetchItems() async throws(CrateRepositoryError) -> [CrateItem] {
        if isFailing {
            failureCount += 1
            throw .storageFailed
        }
        return items
    }

    func add(_ item: CrateItem) async throws(CrateRepositoryError) { items.append(item) }

    func remove(id: CrateItemID) async throws(CrateRepositoryError) {
        if isFailing { throw .storageFailed }
        items = items.filter { $0.id != id }
    }
}
