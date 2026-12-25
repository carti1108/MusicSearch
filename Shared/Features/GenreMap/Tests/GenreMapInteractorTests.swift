import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureGenreMap
import SharedFeatureGenreMapInterface
import SharedFeatureGenreMapTesting
import SharedGenreMapDomain
import SharedGenreMapTesting
import SharedPresentationTesting
import SharedTimeTesting
import Testing

private func node(_ id: String, _ name: String, parents: [String] = [], neighbors: [String] = []) -> GenreMapNode {
    GenreMapNode(id: id, displayName: name, categoryId: "rock", x: 0, y: 0, parentIds: parents, neighborIds: neighbors)
}

/// rock ← shoegaze → dream-pop(이웃), dream-pop도 rock 계보. jazz는 내 영역과 연결 없음(jazz의 이웃은 rock).
private let nodes = [
    node("rock", "Rock"),
    node("shoegaze", "Shoegaze", parents: ["rock"], neighbors: ["dream-pop"]),
    node("dream-pop", "Dream Pop", parents: ["rock"]),
    node("jazz", "Jazz", neighbors: ["rock"]),
]

private let topRatedItem = ArchiveItem(
    id: ArchiveItemID("a1"), kind: .album, title: "Souvlaki", artist: "Slowdive", genreIDs: ["shoegaze"],
    rating: 5, memo: "새벽에 듣기 좋음", listenDate: utc(2025, 1, 1)
)
private let recentItem = ArchiveItem(
    id: ArchiveItemID("a2"), kind: .track, title: "Alison", artist: "Slowdive", genreIDs: ["shoegaze"],
    rating: 4, listenDate: utc(2026, 1, 1)
)

/// 장르 맵(MAP-001).
@MainActor
final class GenreMapInteractorTests {
    private let mapRepository = FakeGenreMapRepository(genreMap: .success(nodes))
    private var archive = InMemoryArchiveRepository(items: [topRatedItem, recentItem])
    private let views = FakeGenreMapViewFactory()
    private let listener = FakeGenreMapListener()
    private let parent = TestParentRouter()
    private var router: (any GenreMapRouting)?

    private var view: FakeGenreMapView { views.views[0] }
    private var state: GenreMapViewState { view.state! }

    private func open() async {
        let useCase = FetchGenreMapSnapshotUseCaseImpl(
            fetchGenreMapUseCase: FetchGenreMapUseCaseImpl(repository: mapRepository, cache: InMemoryGenreMapCache(), bundledNodes: []),
            archiveRepository: archive,
            classifyGenreMapUseCase: ClassifyGenreMapUseCaseImpl()
        )
        let dependency = FakeGenreMapDependency(fetchGenreMapSnapshotUseCase: useCase)
        let router = GenreMapBuilder(dependency: dependency, viewFactory: views).build(listener: listener)
        parent.attach(router)
        self.router = router
        await send(.appeared)
    }

    private func send(_ action: GenreMapViewAction) async {
        view.onAction?(action)
        await runCurrent()
    }

    @Test func 아카이브가있을때_화면이나타나면_모든장르를그리고안내는숨기는지() async {
        // given / when
        await open()

        // then
        #expect(state.genres.map(\.node.id) == ["rock", "shoegaze", "dream-pop", "jazz"])
        #expect(state.genres[1].tier == .mine(itemCount: 2))
        #expect(state.guide == nil)
        #expect(state.isLoading == false)
    }

    @Test func 아카이브가있을때_화면이나타나면_기록이가장많은장르를처음위치로그리는지() async {
        // given / when
        await open()

        // then
        #expect(state.focusGenreID == "shoegaze")
    }

    @Test func 아카이브가비었을때_화면이나타나면_처음위치장르가없는지() async {
        // given
        archive = InMemoryArchiveRepository()

        // when
        await open()

        // then
        #expect(state.focusGenreID == nil)
    }

    @Test func 아카이브가비었을때_화면이나타나면_첫기록안내를그리는지() async {
        // given
        archive = InMemoryArchiveRepository()

        // when
        await open()

        // then
        #expect(state.guide == "첫 곡·앨범을 아카이브해 내 취향 좌표를 찍어보세요")
    }

    @Test func 아카이브가비었을때_화면이나타나면_모든장르를원거리로그리는지() async {
        // given
        archive = InMemoryArchiveRepository()

        // when
        await open()

        // then
        #expect(state.genres.map(\.node.id) == ["rock", "shoegaze", "dream-pop", "jazz"])
        #expect(state.genres.allSatisfy { $0.tier == .distant })
    }

    @Test func 내영역장르를탭하면_저장한기록을최근순으로그린시트인지() async {
        // given
        await open()

        // when
        await send(.genreTapped(id: "shoegaze"))

        // then
        #expect(state.sheet == .mine(MineGenreSheet(
            genreID: "shoegaze", displayName: "Shoegaze", itemCount: 2, items: [recentItem, topRatedItem]
        )))
    }

    @Test func 인접미개척장르를탭하면_연결된내장르시트를그리는지() async {
        // given
        await open()

        // when
        await send(.genreTapped(id: "dream-pop"))

        // then
        #expect(state.sheet == .unexplored(UnexploredGenreSheet(
            genreID: "dream-pop", displayName: "Dream Pop", connectedGenreNames: ["Shoegaze"]
        )))
    }

    @Test func 원거리장르를탭하면_가까운장르시트를그리는지() async {
        // given
        await open()

        // when
        await send(.genreTapped(id: "jazz"))

        // then
        #expect(state.sheet == .distant(DistantGenreSheet(genreID: "jazz", displayName: "Jazz", nearbyGenreNames: ["Rock"])))
    }

    @Test func 아카이브가있을때_화면이나타나면_대분류이름자리와내영역연결선을그리는지() async {
        // when
        await open()

        // then
        #expect(state.categoryCenters == [GenreCategoryCenter(categoryID: "rock", x: 0, y: 0)])
        #expect(state.connections == [
            GenreConnection(fromID: "shoegaze", toID: "dream-pop"),
            GenreConnection(fromID: "shoegaze", toID: "rock"),
        ])
    }

    @Test func 시트가열려있을때_닫으면_시트를지우는지() async {
        // given
        await open()
        await send(.genreTapped(id: "shoegaze"))

        // when
        await send(.sheetDismissed)

        // then
        #expect(state.sheet == nil)
    }

    @Test func 내영역시트일때_저장한기록을누르면_리스너에그기록을넘기는지() async {
        // given
        await open()
        await send(.genreTapped(id: "shoegaze"))

        // when
        await send(.archiveItemTapped(id: topRatedItem.id))

        // then
        #expect(listener.editRequestedItems == [topRatedItem])
    }

    @Test(arguments: [("shoegaze", "Shoegaze"), ("dream-pop", "Dream Pop"), ("jazz", "Jazz")])
    func 세부장르시트가열려있을때_디깅을누르면_위계와상관없이그장르이름을넘기는지(genreID: String, name: String) async {
        // given
        await open()
        await send(.genreTapped(id: genreID))

        // when
        await send(.digTapped)

        // then
        #expect(listener.diggingGenreNames == [name])
    }

    @Test func 시트가닫혀있을때_디깅을누르면_아무것도넘기지않는지() async {
        // given
        await open()

        // when
        await send(.digTapped)

        // then
        #expect(listener.diggingGenreNames.isEmpty)
    }

    @Test func 미개척시트가열린채기록이저장됐을때_다시나타나면_시트가내영역으로바뀌는지() async throws {
        // given
        await open()
        await send(.genreTapped(id: "dream-pop"))
        try await archive.add(ArchiveItem(
            id: ArchiveItemID("a3"), kind: .track, title: "Polaroid", artist: "Lush", genreIDs: ["dream-pop"],
            rating: 3, listenDate: utc(2026, 2, 1)
        ))

        // when
        await send(.appeared)

        // then
        guard case .mine(let sheet) = state.sheet else {
            Issue.record("내 영역 시트가 아니다: \(String(describing: state.sheet))")
            return
        }
        #expect(sheet.genreID == "dream-pop")
        #expect(sheet.itemCount == 1)
    }

    @Test func 기록이저장됐을때_refresh하면_그세부장르를내영역으로다시판정하는지() async throws {
        // given
        await open()
        try await archive.add(ArchiveItem(
            id: ArchiveItemID("a3"), kind: .track, title: "Polaroid", artist: "Lush", genreIDs: ["jazz"],
            rating: 3, listenDate: utc(2026, 2, 1)
        ))

        // when
        router?.refresh()
        await runCurrent()

        // then
        #expect(state.genres.first { $0.node.id == "jazz" }?.tier == .mine(itemCount: 1))
    }

    @Test func 지도를불러오지못했을때_화면이나타나면_오류문구를그리는지() async {
        // given
        mapRepository.genreMapResult = .failure(.invalidRequest(message: "m"))

        // when
        await open()

        // then
        #expect(state.errorMessage == "지도를 불러오지 못했습니다.")
        #expect(state.isLoading == false)
    }

    @Test func 지도를불러오지못한뒤_다시시도하면_지도를그리고오류를지우는지() async {
        // given
        mapRepository.genreMapResult = .failure(.invalidRequest(message: "m"))
        await open()
        mapRepository.genreMapResult = .success(nodes)

        // when
        await send(.retryTapped)

        // then
        #expect(state.errorMessage == nil)
        #expect(state.genres.count == 4)
    }
}
