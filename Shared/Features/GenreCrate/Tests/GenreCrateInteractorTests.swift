import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedCrateDomain
import SharedCrateTesting
import SharedFeatureGenreCrate
import SharedFeatureGenreCrateInterface
import SharedFeatureGenreCrateTesting
import SharedPresentationTesting
import SharedSearchDomain
import SharedSearchTesting
import SharedTimeTesting
import Testing

private let shoegaze = CrateGenre(id: "shoegaze", displayName: "Shoegaze")
private let alison = CrateTrack(
    id: "t1", title: "Alison", artist: "Slowdive", imageURL: "https://i/t1.jpg", albumTitle: "Souvlaki"
)
private let machineGun = CrateTrack(id: "t2", title: "Machine Gun", artist: "Slowdive", albumTitle: "Souvlaki")
private let crate = GenreCrate(genre: shoegaze, tracks: [alison])
private let twoTrackCrate = GenreCrate(genre: shoegaze, tracks: [alison, machineGun])
private let alisonPreview = "https://p/alison.m4a"
private let machineGunPreview = "https://p/machine-gun.m4a"
private let catalogTracks = [
    CatalogTrack(id: CatalogID(provider: "itunes", value: "1"), title: "Alison", artist: "Slowdive", previewURL: alisonPreview),
    CatalogTrack(id: CatalogID(provider: "itunes", value: "2"), title: "Machine Gun", artist: "Slowdive", previewURL: machineGunPreview),
]
private let now = Timestamp(secondsSince1970: 1_700_000_000)
private let calendar = FixedOffsetArchiveCalendar(offsetSeconds: 0, now: now)

/// 저장이 늘 실패하는 대역.
@MainActor
private final class FailingSaveArchiveItemUseCase: SaveArchiveItemUseCase {
    struct Failure: Error {}

    func execute(_ draft: ArchiveItemDraft) async throws -> ArchiveItem { throw Failure() }
}

/// 세부장르 크레이트(MAP-002).
@MainActor
final class GenreCrateInteractorTests {
    private let repository = FakeCrateRepository(crate: .success(crate))
    private let views = FakeGenreCrateViewFactory()
    private let listener = FakeGenreCrateListener()
    private let parent = TestParentRouter()
    private let archive = InMemoryArchiveRepository()
    private var saveArchiveItemUseCase: (any SaveArchiveItemUseCase)?
    private let catalog = FakeMusicCatalog(tracks: .success(catalogTracks))
    private let player = FakeAudioPreviewPlayer()
    private var router: (any ViewableRouting)?

    private var view: FakeGenreCrateView { views.views[0] }
    private var state: GenreCrateViewState { view.state! }

    private func open(excluding recordedTracks: Set<RecordedTrack> = []) async {
        let useCase = FetchGenreCrateUseCaseImpl(repository: repository, musicAppPreference: StubMusicAppPreference())
        let dependency = FakeGenreCrateDependency(
            fetchGenreCrateUseCase: useCase,
            saveArchiveItemUseCase: saveArchiveItemUseCase ?? SaveArchiveItemUseCaseImpl(
                repository: archive, idGenerator: SequentialArchiveItemIDGenerator(), calendar: calendar
            ),
            deleteArchiveItemUseCase: DeleteArchiveItemUseCaseImpl(repository: archive),
            fetchArchiveRecordIndexUseCase: FetchArchiveRecordIndexUseCaseImpl(repository: archive),
            archiveCalendar: calendar,
            findPreviewURLUseCase: FindPreviewURLUseCaseImpl(catalog: catalog),
            audioPreviewPlayer: player
        )
        let router = GenreCrateBuilder(dependency: dependency, viewFactory: views)
            .build(listener: listener, genre: shoegaze, excluding: recordedTracks)
        parent.attach(router)
        self.router = router
        await send(.appeared)
    }

    private func send(_ action: GenreCrateViewAction) async {
        view.onAction?(action)
        await runCurrent()
    }

    @Test func 크레이트가있을때_화면이나타나면_장르이름과곡을그리는지() async {
        // given / when
        await open()

        // then
        #expect(state == GenreCrateViewState(genreName: "Shoegaze", tracks: [alison]))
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
        #expect(state == GenreCrateViewState(genreName: "Shoegaze", tracks: [alison]))
    }

    @Test func 곡에하트를누르면_세부장르를넣은곡기록을바로저장하는지() async throws {
        // given
        await open()

        // when
        await send(.likeTapped(id: "t1"))

        // then
        let items = try await archive.fetchItems()
        #expect(items.count == 1)
        #expect(items.first?.kind == .track)
        #expect(items.first?.title == "Alison")
        #expect(items.first?.artist == "Slowdive")
        #expect(items.first?.albumTitle == "Souvlaki")
        #expect(items.first?.artworkURL == "https://i/t1.jpg")
        #expect(items.first?.genreIDs == ["shoegaze"])
        #expect(items.first?.rating == ArchiveItemDraft.defaultRating)
        #expect(items.first?.listenDate == now)
    }

    @Test func 곡에하트를누르면_하트를채우고리스너에아카이브가바뀌었다고알리는지() async {
        // given
        await open()

        // when
        await send(.likeTapped(id: "t1"))

        // then
        #expect(state.likedTrackIDs == ["t1"])
        #expect(listener.archiveChangeCount == 1)
    }

    @Test func 하트를누른곡일때_다시누르면_방금저장한기록을지우고하트를비우는지() async throws {
        // given
        await open()
        await send(.likeTapped(id: "t1"))

        // when
        await send(.likeTapped(id: "t1"))

        // then
        #expect(try await archive.fetchItems().isEmpty)
        #expect(state.likedTrackIDs.isEmpty)
        #expect(listener.archiveChangeCount == 2)
    }

    @Test func 아카이브에같은곡이있을때_크레이트를열면_그곡하트를채우는지() async throws {
        // given
        try await archive.add(makeItem(id: "a1", title: "alison", artist: "Slowdive"))

        // when
        await open()

        // then
        #expect(state.likedTrackIDs == ["t1"])
    }

    @Test func 아카이브에같은곡이있을때_하트를누르면_지우지않고기존기록을열어달라고알리는지() async throws {
        // given
        let existing = makeItem(id: "a1", title: "Alison", artist: "Slowdive")
        try await archive.add(existing)
        await open()

        // when
        await send(.likeTapped(id: "t1"))

        // then
        #expect(listener.openedItems == [existing])
        #expect(try await archive.fetchItems() == [existing])
        #expect(state.likedTrackIDs == ["t1"])
        #expect(listener.archiveChangeCount == 0)
    }

    @Test func 저장이실패할때_하트를누르면_하트를채우지않고리스너에알리지않는지() async {
        // given
        saveArchiveItemUseCase = FailingSaveArchiveItemUseCase()
        await open()

        // when
        await send(.likeTapped(id: "t1"))

        // then
        #expect(state.likedTrackIDs.isEmpty)
        #expect(listener.archiveChangeCount == 0)
    }

    @Test func 하트를누른곡이있을때_화면을다시그려도_그곡을크레이트에남기는지() async {
        // given
        await open()

        // when
        await send(.likeTapped(id: "t1"))

        // then
        #expect(state.tracks == [alison])
    }

    @Test func 곡으로기록한곡이있을때_화면이나타나면_제목과아티스트가같은곡을빼고그리는지() async {
        // given
        repository.crateResult = .success(GenreCrate(genre: shoegaze, tracks: [alison, machineGun]))

        // when
        await open(excluding: [RecordedTrack(title: "Alison", artist: "Slowdive")])

        // then
        #expect(state.tracks == [machineGun])
    }

    @Test func 모든곡을곡으로기록했을때_화면이나타나면_빈크레이트문구를그리고다시시도는숨기는지() async {
        // given / when
        await open(excluding: [RecordedTrack(title: "Alison", artist: "Slowdive")])

        // then
        #expect(state.tracks.isEmpty)
        #expect(state.message == "해당 장르의 청음 가능한 곡이 아직 없습니다.")
        #expect(state.isRetryAvailable == false)
    }

    @Test func 닫기를누르면_리스너에알리는지() async {
        // given
        await open()

        // when
        await send(.closeTapped)

        // then
        #expect(listener.closeCount == 1)
    }

    // MARK: - 30초 미리듣기(COM-009, MAP-002)

    @Test func 곡의재생을누르면_찾은미리듣기주소로재생하고재생중으로그리는지() async {
        // given
        await open()

        // when
        await send(.playTapped(id: "t1"))

        // then
        #expect(player.playedURLs == [alisonPreview])
        #expect(state.playingTrackID == "t1")
    }

    @Test func 재생중인곡일때_재생을다시누르면_멈추고재생중을지우는지() async {
        // given
        await open()
        await send(.playTapped(id: "t1"))

        // when
        await send(.playTapped(id: "t1"))

        // then
        #expect(player.stopCount == 1)
        #expect(state.playingTrackID == nil)
        #expect(state.previewElapsed == 0)
    }

    @Test func 재생중일때_진행을알리면_진행시간을그리는지() async {
        // given
        await open()
        await send(.playTapped(id: "t1"))

        // when
        player.send(.progress(seconds: 12))
        await runCurrent()

        // then
        #expect(state.previewElapsed == 12)
    }

    @Test func 재생중일때_30초가끝나면_재생중을지우고진행시간을처음으로돌리는지() async {
        // given
        await open()
        await send(.playTapped(id: "t1"))
        player.send(.progress(seconds: 29.5))
        await runCurrent()

        // when
        player.send(.finished)
        await runCurrent()

        // then
        #expect(state.playingTrackID == nil)
        #expect(state.previewElapsed == 0)
    }

    @Test func 곡의재생을누르면_잠금화면에보일곡정보를재생기에넘기는지() async {
        // given
        await open()

        // when
        await send(.playTapped(id: "t1"))

        // then
        #expect(player.playedInfos == [AudioPreviewInfo(title: "Alison", artist: "Slowdive", artworkURL: "https://i/t1.jpg")])
    }

    @Test func 재생중일때_끼어들기로끊기면_재생중을지우고안내없이진행시간을처음으로돌리는지() async {
        // given
        await open()
        await send(.playTapped(id: "t1"))
        player.send(.progress(seconds: 10))
        await runCurrent()

        // when
        player.send(.interrupted)
        await runCurrent()

        // then
        #expect(state.playingTrackID == nil)
        #expect(state.previewElapsed == 0)
        #expect(state.previewUnavailable == nil)
    }

    @Test func 재생중일때_다른곡재생을누르면_그곡만재생하는지() async {
        // given
        repository.crateResult = .success(twoTrackCrate)
        await open()
        await send(.playTapped(id: "t1"))

        // when
        await send(.playTapped(id: "t2"))

        // then
        #expect(player.playedURLs == [alisonPreview, machineGunPreview])
        #expect(state.playingTrackID == "t2")
    }

    @Test func 재생중일때_가운데곡이바뀌면_도착한곡을이어재생하는지() async {
        // given
        repository.crateResult = .success(twoTrackCrate)
        await open()
        await send(.playTapped(id: "t1"))

        // when
        await send(.centeredTrackChanged(id: "t2"))

        // then
        #expect(player.playedURLs == [alisonPreview, machineGunPreview])
        #expect(state.playingTrackID == "t2")
    }

    @Test func 재생중이아닐때_가운데곡이바뀌면_재생하지않는지() async {
        // given
        repository.crateResult = .success(twoTrackCrate)
        await open()

        // when
        await send(.centeredTrackChanged(id: "t2"))

        // then
        #expect(player.playedURLs.isEmpty)
        #expect(state.playingTrackID == nil)
    }

    @Test func 한번재생한곡일때_다시재생하면_주소를다시찾지않는지() async {
        // given
        await open()
        await send(.playTapped(id: "t1"))
        await send(.playTapped(id: "t1"))

        // when
        await send(.playTapped(id: "t1"))

        // then
        #expect(catalog.queries == ["Alison Slowdive"])
        #expect(player.playedURLs == [alisonPreview, alisonPreview])
    }

    @Test func 미리듣기주소가없는곡일때_재생을누르면_지원하지않는곡알림을그리고재생하지않는지() async {
        // given
        catalog.tracksResult = .success([])
        await open()

        // when
        await send(.playTapped(id: "t1"))

        // then
        #expect(player.playedURLs.isEmpty)
        #expect(state.playingTrackID == nil)
        #expect(state.previewUnavailable?.trackID == "t1")
        #expect(GenreCrateViewState.previewUnavailableMessage == "미리듣기를 지원하지 않는 곡입니다")
    }

    @Test func 지원하지않는곡을알린뒤_다시누르면_알림을새로그리는지() async {
        // given
        catalog.tracksResult = .success([])
        await open()
        await send(.playTapped(id: "t1"))
        let first = state.previewUnavailable

        // when
        await send(.playTapped(id: "t1"))

        // then
        #expect(state.previewUnavailable != first)
        #expect(state.previewUnavailable?.trackID == "t1")
    }

    @Test func 재생중일때_재생이실패하면_지원하지않는곡알림을그리고재생중을지우는지() async {
        // given
        await open()
        await send(.playTapped(id: "t1"))

        // when
        player.send(.failed)
        await runCurrent()

        // then
        #expect(state.playingTrackID == nil)
        #expect(state.previewUnavailable?.trackID == "t1")
    }

    @Test func 재생중일때_닫기를누르면_재생을멈추는지() async {
        // given
        await open()
        await send(.playTapped(id: "t1"))

        // when
        await send(.closeTapped)

        // then
        #expect(player.stopCount == 1)
    }

    @Test func 재생중일때_화면을벗어나면_재생을멈추는지() async throws {
        // given
        await open()
        await send(.playTapped(id: "t1"))

        // when
        parent.detach(try #require(router))

        // then
        #expect(player.stopCount == 1)
    }
}
