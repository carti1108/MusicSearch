import RIBs
import SharedCommonDomain
import SharedCrateDomain
import SharedCrateTesting
import SharedFeatureGenreCrate
import SharedFeatureGenreCrateInterface
import SharedFeatureGenreCrateTesting
import SharedPresentationTesting
import SharedTimeTesting
import Testing

private let shoegaze = CrateGenre(id: "shoegaze", displayName: "Shoegaze")
private let souvlaki = CrateAlbum(id: "al1", title: "Souvlaki", artist: "Slowdive", imageURL: nil)
private let alison = CrateTrack(id: "t1", title: "Alison", artist: "Slowdive", albumTitle: "Souvlaki")
private let crate = GenreCrate(genre: shoegaze, albums: [souvlaki], tracks: [alison])

/// 세부장르 크레이트(MAP-002).
@MainActor
final class GenreCrateInteractorTests {
    private let repository = FakeCrateRepository(crate: .success(crate))
    private let views = FakeGenreCrateViewFactory()
    private let listener = FakeGenreCrateListener()
    private let parent = TestParentRouter()

    private var view: FakeGenreCrateView { views.views[0] }
    private var state: GenreCrateViewState { view.state! }

    private func open() async {
        let useCase = FetchGenreCrateUseCaseImpl(repository: repository, musicAppPreference: StubMusicAppPreference())
        let router = GenreCrateBuilder(dependency: FakeGenreCrateDependency(fetchGenreCrateUseCase: useCase), viewFactory: views)
            .build(listener: listener, genre: shoegaze)
        parent.attach(router)
        await send(.appeared)
    }

    private func send(_ action: GenreCrateViewAction) async {
        view.onAction?(action)
        await runCurrent()
    }

    @Test func 크레이트가있을때_화면이나타나면_장르이름과앨범과곡을그리는지() async {
        // given / when
        await open()

        // then
        #expect(state == GenreCrateViewState(genreName: "Shoegaze", albums: [souvlaki], tracks: [alison]))
    }

    @Test func 이미불러왔을때_다시나타나면_다시조회하지않는지() async {
        // given
        await open()

        // when
        await send(.appeared)

        // then
        #expect(repository.requestCount == 1)
    }

    @Test func 청음가능한곡이없을때_화면이나타나면_정책안내문구만그리고다시시도는숨기는지() async {
        // given
        repository.crateResult = .failure(.tracksUnavailable(message: "m"))

        // when
        await open()

        // then
        #expect(state.message == "해당 장르의 청음 가능한 곡이 아직 없습니다.")
        #expect(state.isRetryAvailable == false)
        #expect(state.isLoading == false)
    }

    @Test func 연결에실패했을때_화면이나타나면_오류문구와다시시도를그리는지() async {
        // given
        repository.crateResult = .failure(.unreachable)

        // when
        await open()

        // then
        #expect(state.message == "크레이트를 불러오지 못했습니다.")
        #expect(state.isRetryAvailable)
    }

    @Test func 연결에실패한뒤_다시시도하면_크레이트를다시불러와그리는지() async {
        // given
        repository.crateResult = .failure(.unreachable)
        await open()
        repository.crateResult = .success(crate)

        // when
        await send(.retryTapped)

        // then
        #expect(state == GenreCrateViewState(genreName: "Shoegaze", albums: [souvlaki], tracks: [alison]))
    }

    @Test func 곡을아카이브하기누르면_리스너에곡과세부장르를넘기는지() async {
        // given
        await open()

        // when
        await send(.archiveTrackTapped(id: "t1"))

        // then
        #expect(listener.archivedTracks.map(\.track) == [alison])
        #expect(listener.archivedTracks.map(\.genre) == [shoegaze])
    }

    @Test func 앨범을아카이브하기누르면_리스너에앨범과세부장르를넘기는지() async {
        // given
        await open()

        // when
        await send(.archiveAlbumTapped(id: "al1"))

        // then
        #expect(listener.archivedAlbums.map(\.album) == [souvlaki])
        #expect(listener.archivedAlbums.map(\.genre) == [shoegaze])
    }

    @Test func 닫기를누르면_리스너에알리는지() async {
        // given
        await open()

        // when
        await send(.closeTapped)

        // then
        #expect(listener.closeCount == 1)
    }
}
