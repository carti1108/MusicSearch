import RIBs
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

/// 외부 곡·앨범 검색 화면(ARC-010).
@MainActor
final class SearchInteractorTests {
    private let useCase = StubSearchCatalogUseCase(result: .success(found))
    private let sleeper = ManualSleeper()
    private let views = FakeSearchViewFactory()
    private let listener = FakeSearchListener()
    private let parent = TestParentRouter()
    private let router: any ViewableRouting

    init() {
        let dependency = FakeSearchDependency(searchCatalogUseCase: useCase, sleeper: sleeper)
        router = SearchBuilder(dependency: dependency, viewFactory: views).build(listener: listener)
        parent.attach(router)
    }

    private var view: FakeSearchView { views.views[0] }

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
        view.onAction?(.trackTapped(id: track.id))
        view.onAction?(.albumTapped(id: album.id))

        // then
        #expect(listener.selectedTracks == [track])
        #expect(listener.selectedAlbums == [album])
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
}
