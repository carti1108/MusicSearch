import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureDigging
import SharedFeatureDiggingInterface
import SharedFeatureDiggingTesting
import SharedPresentation
import SharedPresentationTesting
import SharedSearchDomain
import SharedSearchTesting
import SharedTimeTesting
import Testing

private func id(_ value: String) -> CatalogID { CatalogID(provider: "itunes", value: value) }

private func album(_ value: String, _ title: String) -> CatalogAlbum {
    CatalogAlbum(id: id(value), title: title, artist: "Slowdive", artistID: id("528315"))
}

private let souvlaki = album("55", "Souvlaki")
private let souvlakiDeluxe = album("56", "Souvlaki")
private let pygmalion = album("66", "Pygmalion")
private let slowdive = album("77", "Slowdive")

private let ruttiPreview = "https://p/rutti.m4a"
private let rutti = CatalogTrack(
    id: id("201"), title: "Rutti", artist: "Slowdive", artistID: id("528315"),
    albumID: id("66"), albumTitle: "Pygmalion", previewURL: ruttiPreview
)
private let crazyForYou = CatalogTrack(
    id: id("202"), title: "Crazy for You", artist: "Slowdive", artistID: id("528315"),
    albumID: id("66"), albumTitle: "Pygmalion"
)

/// 발매를 연결하지 않은 기록.
private let unlinkedRecord = ArchiveItem(
    id: ArchiveItemID("a1"), kind: .track, title: "Alison", artist: "Slowdive", genreIDs: ["shoegaze"],
    rating: 4, listenDate: Timestamp(secondsSince1970: 0), albumTitle: "Souvlaki"
)
private let linkedRecord = unlinkedRecord.linked(to: ReleaseLink(album: souvlaki)!)
private let sampledRecord = makeItem(id: "a2", title: "Glad", sampleSource: SampleSource(artist: "Slowdive", title: "Alison"))
    .linked(to: ReleaseLink(album: souvlaki)!)

/// 단서 디깅 화면(DIG-003~006, COM-009).
@MainActor
final class DiggingInteractorTests {
    private let archive = InMemoryArchiveRepository(items: [unlinkedRecord])
    private var crate: any CrateRepository = InMemoryCrateRepository()
    private let catalog = FakeMusicCatalog(
        albums: .success([souvlaki]), albumTracks: .success([rutti, crazyForYou])
    )
    private let artistCatalog = FakeArtistAlbumCatalog(result: .success([souvlaki, pygmalion, slowdive]))
    private let genreCatalog = FakeGenreReleaseCatalog(
        albums: .success([slowdive, pygmalion]), tracks: .success([])
    )
    private let player = FakeAudioPreviewPlayer()
    private let views = FakeDiggingViewFactory()
    private let listener = FakeDiggingListener()
    private let parent = TestParentRouter()
    private var router: (any DiggingRouting)?
    private var shuffleCount = 0

    private var view: FakeDiggingView { views.views[0] }
    private var state: DiggingViewState { view.state! }

    /// 섞는 대신 뒤집어 순서를 확인할 수 있게 한다.
    private func open(_ origin: DiggingOrigin = .record(linkedRecord)) async {
        let dependency = FakeDiggingDependency(
            findReleaseUseCase: FindReleaseUseCaseImpl(catalog: catalog),
            linkReleaseUseCase: LinkReleaseUseCaseImpl(repository: archive),
            fetchArtistAlbumsUseCase: FetchArtistAlbumsUseCaseImpl(catalog: artistCatalog),
            fetchReleaseTracksUseCase: FetchAlbumTracksUseCaseImpl(catalog: catalog),
            searchSampleSourceUseCase: SearchSampleSourceUseCaseImpl(catalog: catalog),
            fetchGenreReleasesUseCase: FetchGenreReleasesUseCaseImpl(catalog: genreCatalog),
            fetchCrateUseCase: FetchCrateUseCaseImpl(crateRepository: crate, archiveRepository: archive),
            addCrateItemUseCase: AddCrateItemUseCaseImpl(
                repository: crate, idGenerator: SequentialArchiveItemIDGenerator(),
                calendar: FixedOffsetArchiveCalendar(offsetSeconds: 0, now: Timestamp(secondsSince1970: 1_000))
            ),
            audioPreviewPlayer: player
        )
        let builder = DiggingBuilder(dependency: dependency, viewFactory: views) { [weak self] albums in
            self?.shuffleCount += 1
            return albums.reversed()
        }
        let router = builder.build(listener: listener, origin: origin)
        parent.attach(router)
        self.router = router
        await runCurrent()
    }

    private func send(_ action: DiggingViewAction) async {
        view.onAction?(action)
        await runCurrent()
    }

    /// 다른 앨범 단서를 고르고 Pygmalion을 펼친다.
    private func openPygmalion(from origin: DiggingOrigin = .record(linkedRecord)) async {
        await open(origin)
        await send(.clueTapped(.artistAlbums))
        await send(.releaseTapped(id: pygmalion.id))
    }

    private var releases: [DiggingRelease] {
        guard case .clues(_, .releases(let releases)) = state.content else { return [] }
        return releases
    }

    private var openedTracks: DiggingReleaseTracks? { releases.first { $0.id == pygmalion.id }?.tracks }

    // MARK: - 발매 연결(DIG-006)

    @Test func 맞는발매가하나일때_화면을열면_발매를연결하고단서를고르게하는지() async throws {
        // given / when
        await open(.record(unlinkedRecord))
        await runUntil { listener.archiveChangeCount > 0 }

        // then
        #expect(state.content == .clues(selected: nil, result: nil))
        let saved = try #require(try await archive.fetchItems().first)
        #expect(ReleaseLink(platformIDs: saved.platformIDs) == ReleaseLink(album: souvlaki))
    }

    @Test func 맞는발매가여러개일때_화면을열면_저장하지않고후보를보이는지() async throws {
        // given
        catalog.albumsResult = .success([souvlaki, souvlakiDeluxe])

        // when
        await open(.record(unlinkedRecord))

        // then
        #expect(state.content == .choosingRelease([souvlaki, souvlakiDeluxe]))
        #expect(try await archive.fetchItems() == [unlinkedRecord])
    }

    @Test func 발매후보가보일때_하나를고르면_그발매를기록에연결하는지() async throws {
        // given
        catalog.albumsResult = .success([souvlaki, souvlakiDeluxe])
        await open(.record(unlinkedRecord))

        // when
        await send(.releaseCandidateTapped(id: souvlakiDeluxe.id))
        await runUntil { listener.archiveChangeCount > 0 }

        // then
        #expect(state.content == .clues(selected: nil, result: nil))
        let saved = try #require(try await archive.fetchItems().first)
        #expect(ReleaseLink(platformIDs: saved.platformIDs) == ReleaseLink(album: souvlakiDeluxe))
    }

    @Test func 이미연결한기록일때_화면을열면_발매를다시찾지않는지() async {
        // given / when
        await open()

        // then
        #expect(catalog.queries.isEmpty)
        #expect(state.content == .clues(selected: nil, result: nil))
    }

    @Test func 맞는발매가없을때_다른앨범단서를고르면_앨범을찾지못했다고알리는지() async {
        // given
        catalog.albumsResult = .success([])
        await open(.record(unlinkedRecord))

        // when
        await send(.clueTapped(.artistAlbums))

        // then
        #expect(state.content == .clues(selected: .artistAlbums, result: .empty(.releaseNotFound)))
        #expect(artistCatalog.artistIDs.isEmpty)
    }

    @Test(arguments: [
        (MusicCatalogError.unavailable, DiggingFailure.unavailable), (.rateLimited, .rateLimited),
    ])
    func 발매를찾지못하게막혔을때_화면을열면_이유와함께실패를보이는지(error: MusicCatalogError, failure: DiggingFailure) async {
        // given
        catalog.albumsResult = .failure(error)

        // when
        await open(.record(unlinkedRecord))

        // then
        #expect(state.content == .linkFailed(failure))
    }

    @Test func 발매찾기에실패했을때_다시시도를누르면_발매를연결하는지() async {
        // given
        catalog.albumsResult = .failure(.unavailable)
        await open(.record(unlinkedRecord))
        catalog.albumsResult = .success([souvlaki])

        // when
        await send(.linkRetryTapped)

        // then
        #expect(state.content == .clues(selected: nil, result: nil))
    }

    // MARK: - 같은 아티스트의 다른 앨범(DIG-003-C, D)

    @Test func 발매를연결했을때_다른앨범단서를고르면_출발점발매를빼고섞어보이는지() async {
        // given
        await open()

        // when
        await send(.clueTapped(.artistAlbums))

        // then
        #expect(artistCatalog.artistIDs == [id("528315")])
        #expect(releases == [DiggingRelease(album: slowdive), DiggingRelease(album: pygmalion)])
    }

    @Test func 다른앨범이없을때_다른앨범단서를고르면_없다고알리는지() async {
        // given
        artistCatalog.result = .success([souvlaki])
        await open()

        // when
        await send(.clueTapped(.artistAlbums))

        // then
        #expect(state.content == .clues(selected: .artistAlbums, result: .empty(.noOtherAlbums)))
    }

    @Test func 다른단서를보고왔을때_다른앨범으로돌아오면_다시부르거나섞지않는지() async {
        // given
        await open()
        await send(.clueTapped(.artistAlbums))
        await send(.clueTapped(.sampleSource))

        // when
        await send(.clueTapped(.artistAlbums))

        // then
        #expect(artistCatalog.artistIDs.count == 1)
        #expect(shuffleCount == 1)
        #expect(releases.map(\.id) == [slowdive.id, pygmalion.id])
    }

    @Test func 요청한도를넘었을때_단서를고르면_한도초과를보이는지() async {
        // given
        artistCatalog.result = .failure(.rateLimited)
        await open()

        // when
        await send(.clueTapped(.artistAlbums))

        // then
        #expect(state.content == .clues(selected: .artistAlbums, result: .failed(.rateLimited)))
    }

    @Test func 단서를불러오지못했을때_다시시도를누르면_앨범을보이는지() async {
        // given
        artistCatalog.result = .failure(.unavailable)
        await open()
        await send(.clueTapped(.artistAlbums))
        artistCatalog.result = .success([souvlaki, pygmalion])

        // when
        await send(.clueRetryTapped)

        // then
        #expect(releases.map(\.id) == [pygmalion.id])
    }

    // MARK: - 샘플 원곡(DIG-007)

    @Test func 샘플원곡을적은기록일때_샘플원곡단서를고르면_그곡을검색해보이는지() async {
        // given
        catalog.tracksResult = .success([rutti, crazyForYou])
        await open(.record(sampledRecord))

        // when
        await send(.clueTapped(.sampleSource))

        // then
        #expect(catalog.queries == ["Alison Slowdive"])
        #expect(state.content == .clues(selected: .sampleSource, result: .tracks([rutti, crazyForYou])))
    }

    @Test func 샘플원곡을적지않았을때_샘플원곡단서를고르면_검색하지않고적으라고알리는지() async {
        // given
        await open()

        // when
        await send(.clueTapped(.sampleSource))

        // then
        #expect(state.content == .clues(selected: .sampleSource, result: .empty(.noSampleSource)))
        #expect(catalog.queries.isEmpty)
    }

    @Test func 샘플원곡이검색되지않을때_샘플원곡단서를고르면_찾지못했다고알리는지() async {
        // given
        await open(.record(sampledRecord))

        // when
        await send(.clueTapped(.sampleSource))

        // then
        #expect(state.content == .clues(selected: .sampleSource, result: .empty(.sampleSourceNotFound)))
    }

    // MARK: - 수록곡

    @Test func 다른앨범이보일때_발매를누르면_수록곡을펼치는지() async {
        // given
        await open()
        await send(.clueTapped(.artistAlbums))

        // when
        await send(.releaseTapped(id: pygmalion.id))

        // then
        #expect(releases == [
            DiggingRelease(album: slowdive),
            DiggingRelease(album: pygmalion, isExpanded: true, tracks: .loaded([rutti, crazyForYou])),
        ])
    }

    @Test func 수록곡을듣고있을때_발매를접으면_재생을멈추는지() async {
        // given
        await openPygmalion()
        await send(.previewTapped(trackID: rutti.id))

        // when
        await send(.releaseTapped(id: pygmalion.id))

        // then
        #expect(player.stopCount == 1)
        #expect(state.preview == .idle)
    }

    @Test func 수록곡을불러오지못했을때_다시시도를누르면_수록곡을보이는지() async {
        // given
        catalog.albumTracksResult = .failure(.rateLimited)
        await openPygmalion()
        #expect(openedTracks == .failed(.rateLimited))
        catalog.albumTracksResult = .success([rutti])

        // when
        await send(.releaseRetryTapped(id: pygmalion.id))

        // then
        #expect(openedTracks == .loaded([rutti]))
    }

    // MARK: - 미리듣기(COM-009)

    @Test func 수록곡이보일때_미리듣기를누르면_그곡을재생하는지() async {
        // given
        await openPygmalion()

        // when
        await send(.previewTapped(trackID: rutti.id))

        // then
        #expect(player.playedURLs == [ruttiPreview])
        #expect(state.preview == .playing(rutti.id, elapsed: 0))
    }

    @Test func 미리듣기주소가없는곡일때_미리듣기를누르면_지원하지않는다고알리는지() async {
        // given
        await openPygmalion()

        // when
        await send(.previewTapped(trackID: crazyForYou.id))

        // then
        #expect(player.playedURLs.isEmpty)
        #expect(state.previewUnavailableCount == 1)
    }

    @Test func 듣고있을때_화면을닫으면_재생을멈추는지() async throws {
        // given
        await openPygmalion()
        await send(.previewTapped(trackID: rutti.id))

        // when
        parent.detach(try #require(router))

        // then
        #expect(player.stopCount == 1)
    }

    @Test func 듣고있을때_다른단서를고르면_재생을멈추는지() async {
        // given
        await openPygmalion()
        await send(.previewTapped(trackID: rutti.id))

        // when
        await send(.clueTapped(.sampleSource))

        // then
        #expect(player.stopCount == 1)
    }

    // MARK: - 크레이트에 담기(DIG-004, DIG-005)

    @Test func 수록곡이보일때_담기를누르면_발견경로와함께크레이트에담는지() async throws {
        // given
        await openPygmalion()

        // when
        await send(.addToCrateTapped(trackID: rutti.id))
        await runUntil { listener.crateChangeCount > 0 }

        // then
        let item = try #require(try await crate.fetchItems().first)
        #expect(item.track == CrateTrack(track: rutti, release: pygmalion))
        #expect(item.discoveryPath == DiscoveryPath(originTitle: "Alison", originArtist: "Slowdive", clue: "이 아티스트의 다른 앨범"))
        #expect(state.crateTrackIDs == [rutti.id])
    }

    @Test func 수록곡이보일때_담기를연달아누르면_한번만담는지() async throws {
        // given
        await openPygmalion()

        // when
        view.onAction?(.addToCrateTapped(trackID: rutti.id))
        view.onAction?(.addToCrateTapped(trackID: rutti.id))
        await runUntil { !state.crateTrackIDs.isEmpty }
        await runCurrent()

        // then
        #expect(try await crate.fetchItems().count == 1)
        #expect(listener.crateChangeCount == 1)
    }

    @Test func 이미크레이트에있는곡일때_수록곡을펼치면_담긴곡으로보이는지() async {
        // given
        crate = InMemoryCrateRepository(items: [makeCrateItem(id: "c1", track: CrateTrack(track: rutti, release: pygmalion))])

        // when
        await openPygmalion()
        await runUntil { !state.crateTrackIDs.isEmpty }

        // then
        #expect(state.crateTrackIDs == [rutti.id])
    }

    @Test func 크레이트에저장하지못할때_담기를누르면_실패를알리고다시담을수있는지() async {
        // given
        crate = FailingCrateRepository()
        await openPygmalion()

        // when
        await send(.addToCrateTapped(trackID: rutti.id))

        // then
        #expect(state.addFailureCount == 1)
        #expect(state.crateTrackIDs.isEmpty)
        #expect(state.addingTrackIDs.isEmpty)
    }

    @Test func 크레이트에서곡을뺐을때_화면을다시맞추면_담긴표시를지우는지() async throws {
        // given
        await openPygmalion()
        await send(.addToCrateTapped(trackID: rutti.id))
        await runUntil { !state.crateTrackIDs.isEmpty }
        try await crate.remove(id: try #require(try await crate.fetchItems().first).id)

        // when
        router?.refresh()
        await runUntil { state.crateTrackIDs.isEmpty }

        // then
        #expect(state.crateTrackIDs.isEmpty)
    }

    // MARK: - 크레이트의 곡에서 다시 디깅(DIG-004-D)

    @Test func 크레이트에담은곡에서시작했을때_다른앨범을담으면_그곡을출발점으로남기는지() async throws {
        // given
        let origin = makeCrateItem(id: "c1", track: CrateTrack(track: crazyForYou, release: slowdive))
        await openPygmalion(from: .crateItem(origin))

        // when
        await send(.addToCrateTapped(trackID: rutti.id))
        await runUntil { listener.crateChangeCount > 0 }

        // then
        #expect(catalog.queries.isEmpty)
        #expect(try await crate.fetchItems().first?.discoveryPath.originTitle == "Crazy for You")
    }

    @Test func 발매와아티스트를모르는크레이트의곡일때_화면을열면_발매부터찾는지() async {
        // given
        let origin = makeCrateItem(id: "c1", track: CrateTrack(title: "Alison", artist: "Slowdive", albumTitle: "Souvlaki"))

        // when
        await open(.crateItem(origin))

        // then
        #expect(catalog.queries == ["Souvlaki Slowdive"])
        #expect(state.content == .clues(selected: nil, result: nil))
    }

    // MARK: - 장르 지도에서 시작(MAP-002)

    private static let shoegaze = DiggingOrigin.genre(name: "shoegaze")

    @Test func 세부장르에서시작했을때_화면을열면_발매를찾아섞고첫커버를가려보이는지() async {
        // given / when
        await open(Self.shoegaze)

        // then
        #expect(genreCatalog.albumGenreNames == ["shoegaze"])
        #expect(state.content == .clues(
            selected: .genre("shoegaze"),
            result: .releases([DiggingRelease(album: pygmalion), DiggingRelease(album: slowdive)])
        ))
        #expect(state.coverID == pygmalion.id)
        #expect(shuffleCount == 1)
        #expect(catalog.queries.isEmpty)
    }

    @Test func 세부장르의발매가없을때_화면을열면_없다고알리는지() async {
        // given
        genreCatalog.albumsResult = .success([])

        // when
        await open(Self.shoegaze)

        // then
        #expect(state.content == .clues(selected: .genre("shoegaze"), result: .empty(.noGenreReleases)))
    }

    @Test func 세부장르의발매를불러오지못했을때_다시시도를누르면_발매를보이는지() async {
        // given
        genreCatalog.albumsResult = .failure(.rateLimited)
        await open(Self.shoegaze)
        #expect(state.content == .clues(selected: .genre("shoegaze"), result: .failed(.rateLimited)))
        genreCatalog.albumsResult = .success([pygmalion])

        // when
        await send(.clueRetryTapped)

        // then
        #expect(genreReleases == [DiggingRelease(album: pygmalion)])
        #expect(state.coverID == pygmalion.id)
    }

    @Test func 커버가가려져있을때_가운데커버를누르면_발매를들추고수록곡을불러오는지() async {
        // given
        await open(Self.shoegaze)

        // when
        await send(.releaseTapped(id: pygmalion.id))

        // then
        #expect(genreReleases.first == DiggingRelease(
            album: pygmalion, isExpanded: true, tracks: .loaded([rutti, crazyForYou])
        ))
    }

    @Test func 옆에있는커버일때_누르면_들추지않고그커버를가운데로옮기는지() async {
        // given
        await open(Self.shoegaze)

        // when
        await send(.releaseTapped(id: slowdive.id))

        // then
        #expect(state.coverID == slowdive.id)
        #expect(genreReleases.map(\.isExpanded) == [false, false])
    }

    @Test func 들춘발매의곡을듣고있을때_다른커버로넘기면_재생을멈추는지() async {
        // given
        await open(Self.shoegaze)
        await send(.releaseTapped(id: pygmalion.id))
        await send(.previewTapped(trackID: rutti.id))

        // when
        await send(.coverCentered(id: slowdive.id))

        // then
        #expect(player.stopCount == 1)
        #expect(state.preview == .idle)
        #expect(state.coverID == slowdive.id)
    }

    @Test func 들춘커버를지나갔을때_다시돌아오면_들춘채로보이는지() async {
        // given
        await open(Self.shoegaze)
        await send(.releaseTapped(id: pygmalion.id))
        await send(.coverCentered(id: slowdive.id))

        // when
        await send(.coverCentered(id: pygmalion.id))

        // then
        #expect(genreReleases.first?.isExpanded == true)
    }

    @Test func 들춘발매의수록곡이보일때_담기를누르면_장르지도에서출발한발견경로를남기는지() async throws {
        // given
        await open(Self.shoegaze)
        await send(.releaseTapped(id: pygmalion.id))

        // when
        await send(.addToCrateTapped(trackID: rutti.id))
        await runUntil { listener.crateChangeCount > 0 }

        // then
        let item = try #require(try await crate.fetchItems().first)
        #expect(item.track == CrateTrack(track: rutti, release: pygmalion))
        #expect(item.discoveryPath == DiscoveryPath(originTitle: "장르 지도", originArtist: "", clue: "shoegaze"))
        #expect(state.crateTrackIDs == [rutti.id])
    }

    private var genreReleases: [DiggingRelease] {
        guard case .clues(.genre, .releases(let releases)) = state.content else { return [] }
        return releases
    }

    // MARK: - 이동

    @Test func 듣고있을때_크레이트를누르면_재생을멈추고크레이트를요청하는지() async {
        // given
        await openPygmalion()
        await send(.previewTapped(trackID: rutti.id))

        // when
        await send(.crateTapped)

        // then
        #expect(player.stopCount == 1)
        #expect(listener.crateRequestCount == 1)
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

/// 비어 있고 담을 수 없는 크레이트.
private struct FailingCrateRepository: CrateRepository {
    func fetchItems() async throws(CrateRepositoryError) -> [CrateItem] { [] }
    func add(_ item: CrateItem) async throws(CrateRepositoryError) { throw .storageFailed }
    func remove(id: CrateItemID) async throws(CrateRepositoryError) { throw .storageFailed }
}
