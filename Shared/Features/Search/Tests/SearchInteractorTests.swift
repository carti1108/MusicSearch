import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureSearch
import SharedFeatureSearchInterface
import SharedFeatureSearchTesting
import SharedSearchDomain
import SharedSearchTesting
import SharedPresentationTesting
import SharedTimeTesting
import Testing

private let track = CatalogTrack(id: CatalogID(provider: "fake", value: "t1"), title: "Alison", artist: "Slowdive")
private let album = CatalogAlbum(id: CatalogID(provider: "fake", value: "a1"), title: "Souvlaki", artist: "Slowdive")
private let found = CatalogSearchResult(tracks: [track], albums: [album])
private let emptyNotice = "검색 결과가 없습니다."
private let now = Timestamp(secondsSince1970: 1_700_000_000)
private let calendar = FixedOffsetArchiveCalendar(offsetSeconds: 0, now: now)
private let shoegazeSuggestion = GenreSuggestion(id: "shoegaze", displayName: "Shoegaze", categoryId: "rock")

/// 외부 곡·앨범 검색 화면(ARC-010).
@MainActor
final class SearchInteractorTests {
    private let useCase = StubSearchCatalogUseCase(result: .success(found))
    private let sleeper = ManualSleeper()
    private let views = FakeSearchViewFactory()
    private let listener = FakeSearchListener()
    private let parent = TestParentRouter()
    private let archive = InMemoryArchiveRepository()
    private let suggestions = FakeGenreSuggestionRepository(suggest: .success([shoegazeSuggestion]))
    private let dependency: FakeSearchDependency
    private let router: any SearchRouting

    init() {
        dependency = FakeSearchDependency(
            searchCatalogUseCase: useCase,
            sleeper: sleeper,
            fetchArchiveRecordIndexUseCase: FetchArchiveRecordIndexUseCaseImpl(repository: archive),
            saveArchiveItemUseCase: SaveArchiveItemUseCaseImpl(
                repository: archive, idGenerator: SequentialArchiveItemIDGenerator(), calendar: calendar
            ),
            deleteArchiveItemUseCase: DeleteArchiveItemUseCaseImpl(repository: archive),
            suggestGenresUseCase: SuggestGenresUseCaseImpl(repository: suggestions),
            archiveCalendar: calendar
        )
        router = SearchBuilder(dependency: dependency, viewFactory: views).build(listener: listener)
        parent.attach(router)
    }

    private var view: FakeSearchView { views.views[0] }

    private func send(_ action: SearchViewAction) async {
        view.onAction?(action)
        await runCurrent()
    }

    private func showResults() async {
        await type("slowdive")
        await sleeper.advance(by: .milliseconds(500))
    }

    private func type(_ query: String) async {
        view.onAction?(.queryChanged(query))
        await runCurrent()
    }

    @Test func 검색어를입력했을때_499ms가지나면_아직검색하지않는지() async {
        // given
        await type("slowdive")

        // when
        await sleeper.advance(by: .milliseconds(499))

        // then
        #expect(useCase.queries.isEmpty)
        #expect(view.state == SearchViewState(query: "slowdive"))
    }

    @Test func 검색어를입력했을때_500ms가지나면_검색해결과를그리는지() async {
        // given
        await type("slowdive")

        // when
        await sleeper.advance(by: .milliseconds(500))

        // then
        #expect(useCase.queries == ["slowdive"])
        #expect(view.state == SearchViewState(query: "slowdive", tracks: [track], albums: [album]))
    }

    @Test func 검색어를입력했을때_500ms가지나면_로딩을먼저그리는지() async {
        // given
        await type("slowdive")

        // when
        await sleeper.advance(by: .milliseconds(500))

        // then
        #expect(view.states.contains(SearchViewState(query: "slowdive", isLoading: true)))
        #expect(view.state?.isLoading == false)
    }

    @Test func 입력한지300ms뒤에이어서입력했을때_다시499ms가지나면_검색하지않는지() async {
        // given
        await type("slow")
        await sleeper.advance(by: .milliseconds(300))
        await type("slowdive")

        // when
        await sleeper.advance(by: .milliseconds(499))

        // then
        #expect(useCase.queries.isEmpty)
    }

    @Test func 입력한지300ms뒤에이어서입력했을때_다시500ms가지나면_마지막검색어로한번만검색하는지() async {
        // given
        await type("slow")
        await sleeper.advance(by: .milliseconds(300))
        await type("slowdive")

        // when
        await sleeper.advance(by: .milliseconds(500))

        // then
        #expect(useCase.queries == ["slowdive"])
    }

    @Test func 결과가0건일때_검색하면_안내문구를보이는지() async {
        // given
        useCase.result = .success(CatalogSearchResult())

        // when
        await type("zzz")
        await sleeper.advance(by: .milliseconds(500))

        // then
        #expect(view.state == SearchViewState(query: "zzz", notice: emptyNotice))
    }

    @Test(arguments: [MusicCatalogError.unavailable, .malformedResponse])
    func 검색이실패할때_검색하면_같은안내문구를보이는지(error: MusicCatalogError) async {
        // given
        useCase.result = .failure(error)

        // when
        await type("slowdive")
        await sleeper.advance(by: .milliseconds(500))

        // then
        #expect(view.state == SearchViewState(query: "slowdive", notice: emptyNotice))
    }

    @Test func 검색결과가보일때_검색어를지우면_다시검색하지않고결과와안내문구를비우는지() async {
        // given
        await type("slowdive")
        await sleeper.advance(by: .milliseconds(500))

        // when
        await type("  ")
        await sleeper.advance(by: .milliseconds(500))

        // then
        #expect(useCase.queries == ["slowdive"])
        #expect(view.state == SearchViewState(query: "  "))
    }

    @Test func 검색결과가보일때_곡이나앨범을고르면_리스너에알리는지() async {
        // given
        await type("slowdive")
        await sleeper.advance(by: .milliseconds(500))

        // when
        await send(.trackTapped(id: track.id))
        await send(.albumTapped(id: album.id))

        // then
        #expect(listener.selectedTracks == [track])
        #expect(listener.selectedAlbums == [album])
    }

    @Test func 같은기록이있을때_곡을고르면_기존기록을열어달라고알리는지() async throws {
        // given
        let existing = makeItem(id: "a1", title: "alison", artist: "Slowdive")
        try await archive.add(existing)
        await showResults()

        // when
        await send(.trackTapped(id: track.id))

        // then
        #expect(listener.openedItems == [existing])
        #expect(listener.selectedTracks.isEmpty)
    }

    @Test func 같은기록이있을때_검색결과가오면_그결과하트를채우는지() async throws {
        // given
        try await archive.add(makeItem(id: "a1", kind: .album, title: "Souvlaki", artist: "Slowdive"))

        // when
        await showResults()

        // then
        #expect(view.state?.savedResultIDs == [album.id])
    }

    @Test func 빈하트일때_누르면_제안장르와기본값으로바로저장하는지() async throws {
        // given
        await showResults()

        // when
        await send(.trackHeartTapped(id: track.id))

        // then
        let saved = try #require(try await archive.fetchItems().first)
        #expect(saved.kind == .track)
        #expect(saved.title == "Alison")
        #expect(saved.genreIDs == ["shoegaze"])
        #expect(saved.rating == ArchiveItemDraft.defaultRating)
        #expect(saved.listenDate == now)
    }

    @Test func 빈하트일때_누르면_하트를채우고아카이브가바뀌었다고알리는지() async {
        // given
        await showResults()

        // when
        await send(.albumHeartTapped(id: album.id))

        // then
        #expect(view.state?.savedResultIDs == [album.id])
        #expect(listener.archiveChangeCount == 1)
    }

    @Test func 장르제안이없을때_하트를누르면_저장하지않고새기록화면을여는지() async throws {
        // given
        suggestions.suggestResult = .success([])
        await showResults()

        // when
        await send(.trackHeartTapped(id: track.id))

        // then
        #expect(try await archive.fetchItems().isEmpty)
        #expect(listener.selectedTracks == [track])
    }

    @Test func 이화면에서하트로저장했을때_다시누르면_기록을지우고하트를비우는지() async throws {
        // given
        await showResults()
        await send(.trackHeartTapped(id: track.id))

        // when
        await send(.trackHeartTapped(id: track.id))

        // then
        #expect(try await archive.fetchItems().isEmpty)
        #expect(view.state?.savedResultIDs == [])
        #expect(listener.archiveChangeCount == 2)
    }

    @Test func 이미있던기록일때_하트를누르면_지우지않고기존기록을열어달라고알리는지() async throws {
        // given
        let existing = makeItem(id: "a1", title: "Alison", artist: "Slowdive")
        try await archive.add(existing)
        await showResults()

        // when
        await send(.trackHeartTapped(id: track.id))

        // then
        #expect(listener.openedItems == [existing])
        #expect(try await archive.fetchItems() == [existing])
    }

    @Test func 검색결과가보일때_아카이브가바뀌어새로고치면_하트를다시그리는지() async throws {
        // given
        await showResults()
        try await archive.add(makeItem(id: "a1", title: "Alison", artist: "Slowdive"))

        // when
        router.refresh()
        await runCurrent()

        // then
        #expect(view.state?.savedResultIDs == [track.id])
    }

    // MARK: - 음악 인식(SRC-013)

    /// 인식기가 있는 플랫폼의 검색 화면을 새로 붙인다.
    private func attachSearchWithRecognizer() -> FakeSearchView {
        dependency.isMusicRecognitionAvailable = true
        parent.attach(SearchBuilder(dependency: dependency, viewFactory: views).build(listener: listener))
        return views.views[1]
    }

    @Test func 인식기가있을때_화면을열면_음악인식버튼을보이는지() {
        // given / when
        let view = attachSearchWithRecognizer()

        // then
        #expect(view.state == SearchViewState(canRecognizeMusic: true))
    }

    @Test func 인식기가없을때_검색하면_음악인식버튼을보이지않는지() async {
        // given / when
        await showResults()

        // then
        #expect(view.state?.canRecognizeMusic == false)
    }

    @Test func 인식기가있을때_검색어를지우면_음악인식버튼은남는지() {
        // given
        let view = attachSearchWithRecognizer()
        view.onAction?(.queryChanged("slowdive"))

        // when
        view.onAction?(.queryChanged(""))

        // then
        #expect(view.state == SearchViewState(canRecognizeMusic: true))
    }

    @Test func 음악인식을누르면_리스너에인식화면을요청하는지() {
        // given / when
        view.onAction?(.recognizeMusicTapped)

        // then
        #expect(listener.musicRecognitionCount == 1)
    }

    @Test func 직접입력을누르면_리스너에빈기록을요청하는지() {
        // given / when
        view.onAction?(.manualEntryTapped)

        // then
        #expect(listener.manualEntryCount == 1)
    }

    @Test func 뒤로가기를누르면_리스너에닫힘을알리는지() {
        // given / when
        view.onAction?(.closeTapped)

        // then
        #expect(listener.closeCount == 1)
    }

    @Test func 검색어를입력했을때_화면이떨어지면_검색하지않고입력도받지않는지() async {
        // given
        await type("slowdive")

        // when
        parent.detach(router)
        await sleeper.advance(by: .milliseconds(500))

        // then
        #expect(useCase.queries.isEmpty)
        #expect(view.onAction == nil)
    }

    @Test func 빈하트일때_누르면_담았다는알림을남기는지() async {
        // given
        await showResults()

        // when
        await send(.trackHeartTapped(id: track.id))

        // then
        #expect(view.state?.heartFeedback?.kind == .saved)
    }

    @Test func 하트로저장했을때_다시누르면_뺐다는알림을남기는지() async {
        // given
        await showResults()
        await send(.trackHeartTapped(id: track.id))

        // when
        await send(.trackHeartTapped(id: track.id))

        // then
        #expect(view.state?.heartFeedback?.kind == .removed)
    }

    @Test func 같은알림이이어질때_두번째알림도_새알림인지() async {
        // given
        await showResults()
        await send(.trackHeartTapped(id: track.id))
        let first = view.state?.heartFeedback

        // when
        await send(.albumHeartTapped(id: album.id))

        // then
        #expect(view.state?.heartFeedback?.kind == .saved)
        #expect(view.state?.heartFeedback != first)
    }

    @Test func 이미있던기록일때_하트를누르면_알림을남기지않는지() async throws {
        // given
        try await archive.add(makeItem(id: "a1", title: "Alison", artist: "Slowdive"))
        await showResults()

        // when
        await send(.trackHeartTapped(id: track.id))

        // then
        #expect(view.state?.heartFeedback == nil)
    }
}

