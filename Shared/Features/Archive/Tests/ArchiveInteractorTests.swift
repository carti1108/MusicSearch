import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureArchive
import SharedFeatureArchiveInterface
import SharedFeatureArchiveTesting
import SharedPresentationTesting
import SharedTimeTesting
import Testing

private let old = makeItem(id: "old", genreIDs: ["shoegaze"], listenDate: utc(2025, 1, 1))
private let new = makeItem(id: "new", genreIDs: ["shoegaze", "dream-pop"], listenDate: utc(2026, 3, 1))
private let album = makeItem(id: "album", kind: .album, genreIDs: ["ambient"], listenDate: utc(2025, 6, 1))

/// 아카이브 메인 화면(ARC-005, ARC-008, ARC-009, ARC-019).
@MainActor
final class ArchiveInteractorTests {
    private let repository = InMemoryArchiveRepository(items: [old, new, album])
    private let views = FakeArchiveViewFactory()
    private let listener = FakeArchiveListener()
    private let parent = TestParentRouter()
    private var router: (any ArchiveRouting)?
    private var displayPreference = StubArchiveDisplayPreference()
    /// 기본은 빈 체크리스트. 체크 테스트만 목록을 넣는다(ARC-022).
    private let checklistPreference = StubChecklistPreference(storedChecklist: Checklist(items: []))
    /// 길게 누르기 메뉴의 듣기가 열 앱(ARC-023).
    private let musicApps = StubMusicAppPreference()
    private var crate: any CrateRepository = InMemoryCrateRepository(items: [makeCrateItem(id: "c1"), makeCrateItem(id: "c2")])

    private var view: FakeArchiveView { views.views[0] }

    /// `deleteRepository`를 따로 주면 삭제만 그 저장소로 한다(삭제 실패 재현용).
    private func attach(
        repository: (any ArchiveRepository)? = nil,
        deleteRepository: (any ArchiveRepository)? = nil
    ) {
        let repository = repository ?? self.repository
        let dependency = FakeArchiveDependency(
            fetchArchiveOverviewUseCase: FetchArchiveOverviewUseCaseImpl(repository: repository),
            deleteArchiveItemUseCase: DeleteArchiveItemUseCaseImpl(repository: deleteRepository ?? repository),
            fetchArchiveDisplayModeUseCase: FetchArchiveDisplayModeUseCaseImpl(preference: displayPreference),
            saveArchiveDisplayModeUseCase: SaveArchiveDisplayModeUseCaseImpl(preference: displayPreference),
            fetchChecklistUseCase: FetchChecklistUseCaseImpl(preference: checklistPreference),
            fetchCrateUseCase: FetchCrateUseCaseImpl(crateRepository: crate, archiveRepository: repository),
            musicAppPreference: musicApps
        )
        let router = ArchiveBuilder(dependency: dependency, viewFactory: views).build(listener: listener)
        parent.attach(router)
        self.router = router
    }

    private func appear() async {
        view.onAction?(.appeared)
        await runCurrent()
    }

    @Test func 화면을그린뒤기록이추가됐을때_refresh하면_새항목까지다시그리는지() async throws {
        // given
        attach()
        await appear()
        let added = makeItem(id: "added", genreIDs: ["jazz"], listenDate: utc(2026, 5, 1))
        try await repository.add(added)

        // when
        router?.refresh()
        await runCurrent()

        // then
        #expect(view.state?.items.first == added)
    }

    @Test func 화면을그린뒤_장르필터를적용하면_그장르만으로거른목록과필터를그리는지() async {
        // given
        attach()
        await appear()

        // when
        router?.applyGenreFilter("dream-pop")
        await runCurrent()

        // then
        #expect(view.state?.items == [new])
        #expect(view.state?.filter == ArchiveListFilter(genreIDs: ["dream-pop"]))
    }

    @Test func 항목이있을때_화면이나타나면_최신순목록을그리는지() async {
        // given
        attach()

        // when
        await appear()

        // then
        #expect(view.state == ArchiveViewState(
            items: [new, album, old],
            genreIDs: ["ambient", "dream-pop", "shoegaze"],
            crateCount: 2
        ))
    }

    @Test func 항목이없을때_화면이나타나면_빈목록을그리는지() async {
        // given
        attach(repository: InMemoryArchiveRepository())

        // when
        await appear()

        // then
        #expect(view.state == ArchiveViewState(items: [], crateCount: 2))
    }

    @Test func 목록이보일때_항목을삭제하면_저장이끝나기전에목록에서빼는지() async throws {
        // given
        attach()
        await appear()

        // when
        view.onAction?(.deleteTapped(id: old.id))

        // then
        #expect(view.state == ArchiveViewState(
            items: [new, album],
            genreIDs: ["ambient", "dream-pop", "shoegaze"],
            crateCount: 2
        ))
        await runCurrent()
        #expect(try await repository.fetchItems().map(\.id) == [new.id, album.id])
    }

    @Test func 삭제가실패했을때_항목을삭제하면_다시불러와항목이돌아오는지() async {
        // given
        attach(deleteRepository: InMemoryArchiveRepository())
        await appear()

        // when
        view.onAction?(.deleteTapped(id: old.id))
        await runUntil { view.state?.items.count == 3 }

        // then
        #expect(view.state?.items == [new, album, old])
    }

    @Test func 목록이보일때_필터를바꾸면_조건에맞는항목만그리는지() async {
        // given
        attach()
        await appear()

        // when
        view.onAction?(.filterChanged(ArchiveListFilter(kind: .track).togglingGenre("shoegaze")))

        // then
        #expect(view.state?.items == [new, old])
        #expect(view.state?.filter == ArchiveListFilter(kind: .track, genreIDs: ["shoegaze"]))
    }

    @Test func 필터가켜져있을때_다시불러오면_필터를유지하는지() async {
        // given
        attach()
        await appear()
        view.onAction?(.filterChanged(ArchiveListFilter(kind: .album)))

        // when
        await appear()

        // then
        #expect(view.state?.items == [album])
    }

    @Test func 추가와검색과폴더와크레이트버튼을누르면_리스너에차례로알리는지() async {
        // given
        attach()

        // when
        view.onAction?(.addTapped)
        view.onAction?(.searchTapped)
        view.onAction?(.foldersTapped)
        view.onAction?(.crateTapped)

        // then
        #expect(listener.events == [.add, .search, .folders, .crate])
    }

    @Test func 크레이트를읽지못할때_화면을열면_곡수없이목록은보이는지() async {
        // given
        crate = FailingCrateRepository()
        attach()

        // when
        await appear()

        // then
        #expect(view.state?.items.isEmpty == false)
        #expect(view.state?.crateCount == 0)
    }

    @Test func 크레이트에서곡을뺐을때_다시불러오면_줄어든곡수를그리는지() async throws {
        // given
        attach()
        await appear()
        try await crate.remove(id: CrateItemID("c1"))

        // when
        router?.refresh()
        await runUntil { view.state?.crateCount == 1 }

        // then
        #expect(view.state?.crateCount == 1)
    }

    @Test func 목록이보일때_항목을누르면_리스너에그항목을알리는지() async {
        // given
        attach()
        await appear()

        // when
        view.onAction?(.itemTapped(id: album.id))

        // then
        #expect(listener.events == [.item(album.id)])
    }

    @Test func 저장된보기가있을때_화면이나타나면_그보기로그리는지() async {
        // given
        displayPreference = StubArchiveDisplayPreference(storedMode: .grid)
        attach()

        // when
        await appear()

        // then
        #expect(view.state?.displayMode == .grid)
    }

    @Test func 목록이보일때_보기를바꾸면_그보기로그리고저장하는지() async {
        // given
        attach()
        await appear()

        // when
        view.onAction?(.displayModeChanged(.list))

        // then
        #expect(view.state?.displayMode == .list)
        #expect(displayPreference.storedMode == .list)
    }

    @Test func 화면이떨어지면_입력을받지않는지() async {
        // given
        attach()

        // when
        parent.detach(try! #require(router))

        // then
        #expect(view.onAction == nil)
    }

    @Test func 태그가달린기록이있을때_보이면_필터에보일태그를많이쓴순으로그리는지() async {
        // given
        attach(repository: InMemoryArchiveRepository(items: [
            makeItem(id: "1", tags: ["#드라이브"]),
            makeItem(id: "2", tags: ["#새벽", "#드라이브"]),
        ]))

        // when
        await appear()

        // then
        #expect(view.state?.tags == ["#드라이브", "#새벽"])
    }

    @Test func 태그필터를고르면_그태그가달린기록만그리는지() async {
        // given
        attach(repository: InMemoryArchiveRepository(items: [
            makeItem(id: "1", tags: ["#드라이브"]),
            makeItem(id: "2", tags: ["#새벽"]),
        ]))
        await appear()

        // when
        view.onAction?(.filterChanged(ArchiveListFilter().togglingTag("#새벽")))
        await runCurrent()

        // then
        #expect(view.state?.items.map(\.id.rawValue) == ["2"])
    }

    @Test func 체크리스트가있을때_화면이나타나면_필터시트에그리는지() async {
        // given
        checklistPreference.store(.standard)
        attach()

        // when
        await appear()

        // then
        #expect(view.state?.checklist == .standard)
    }

    @Test func 체크조건이걸린채항목을지웠을때_다시나타나면_지운체크조건만빠지는지() async {
        // given
        checklistPreference.store(.standard)
        attach()
        await appear()
        view.onAction?(.filterChanged(ArchiveListFilter(checkIDs: [.intro, .untilEnd])))
        await runCurrent()
        checklistPreference.store(Checklist.standard.removing(.intro))

        // when
        await appear()

        // then
        #expect(view.state?.filter == ArchiveListFilter(checkIDs: [.untilEnd]))
        #expect(view.state?.checklist.items.map(\.id) == [.untilOneMinute, .untilEnd])
    }

    @Test func 애플뮤직을골랐을때_화면이나타나면_길게누르기메뉴에쓸앱을그리는지() async {
        // given
        musicApps.select(.appleMusic)
        attach()

        // when
        await appear()

        // then
        #expect(view.state?.musicApp == .appleMusic)
    }

    @Test func 화면을그린뒤설정에서앱을바꿨을때_다시나타나면_바뀐앱을그리는지() async {
        // given
        attach()
        await appear()
        musicApps.select(.appleMusic)

        // when
        await appear()

        // then
        #expect(view.state?.musicApp == .appleMusic)
    }
}

private struct FailingCrateRepository: CrateRepository {
    func fetchItems() async throws(CrateRepositoryError) -> [CrateItem] { throw .storageFailed }
    func add(_ item: CrateItem) async throws(CrateRepositoryError) { throw .storageFailed }
    func remove(id: CrateItemID) async throws(CrateRepositoryError) { throw .storageFailed }
}
