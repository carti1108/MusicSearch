import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureMusicRecognition
import SharedFeatureMusicRecognitionInterface
import SharedFeatureMusicRecognitionTesting
import SharedPresentationTesting
import SharedSearchDomain
import SharedSearchTesting
import SharedTimeTesting
import Testing

private let alison = RecognizedTrack(title: "Alison", artist: "Slowdive")
private let candidate = CatalogTrack(
    id: CatalogID(provider: "fake", value: "t1"), title: "Alison", artist: "Slowdive", albumTitle: "Souvlaki"
)
private let album = CatalogAlbum(id: CatalogID(provider: "fake", value: "a1"), title: "Souvlaki", artist: "Slowdive")

/// 음악 인식 화면(SRC-013): 듣기 → 카탈로그 검색 → 기록할 곡 고르기.
@MainActor
final class MusicRecognitionInteractorTests {
    private let recognizer = FakeMusicRecognizer()
    private let searchCatalog = StubSearchCatalogUseCase(
        result: .success(CatalogSearchResult(tracks: [candidate], albums: [album]))
    )
    private let archive = InMemoryArchiveRepository()
    private let sleeper = ManualSleeper()
    private let views = FakeMusicRecognitionViewFactory()
    private let listener = FakeMusicRecognitionListener()
    private let parent = TestParentRouter()
    private let router: any ViewableRouting

    init() {
        let dependency = FakeMusicRecognitionDependency(
            musicRecognizer: recognizer,
            searchCatalogUseCase: searchCatalog,
            fetchArchiveRecordIndexUseCase: FetchArchiveRecordIndexUseCaseImpl(repository: archive),
            sleeper: sleeper
        )
        router = MusicRecognitionBuilder(dependency: dependency, viewFactory: views).build(listener: listener)
    }

    private var view: FakeMusicRecognitionView { views.views[0] }

    /// 화면을 연다. `result`가 없으면 인식기가 계속 듣는다.
    private func open(hearing result: Result<RecognizedTrack, MusicRecognizerError>? = nil) async {
        recognizer.result = result
        parent.attach(router)
        await runCurrent()
    }

    private func send(_ action: MusicRecognitionViewAction) async {
        view.onAction?(action)
        await runCurrent()
    }

    // MARK: - 듣기

    @Test func 화면을열면_바로듣기시작하는지() async {
        // given / when
        await open()

        // then
        #expect(recognizer.recognizeCount == 1)
        #expect(view.state == .listening)
    }

    @Test func 듣는중일때_14초가지나면_계속듣는지() async {
        // given
        await open()

        // when
        await sleeper.advance(by: .seconds(14))

        // then
        #expect(view.state == .listening)
        #expect(recognizer.cancelCount == 0)
    }

    @Test func 듣는중일때_15초가지나면_듣기를멈추고못찾음을보이는지() async {
        // given
        await open()

        // when
        await sleeper.advance(by: .seconds(15))
        await runUntil { recognizer.cancelCount == 1 }

        // then
        #expect(recognizer.cancelCount == 1)
        #expect(view.state == .failed(.notFound))
    }

    @Test func 듣는중일때_취소하면_듣기를멈추고듣기전으로돌아가는지() async {
        // given
        await open()

        // when
        await send(.cancelTapped)
        await runUntil { recognizer.cancelCount == 1 }

        // then
        #expect(recognizer.cancelCount == 1)
        #expect(view.state == .ready)
    }

    @Test func 듣기를취소했을때_15초가지나면_듣기전상태그대로인지() async {
        // given
        await open()
        await send(.cancelTapped)

        // when
        await sleeper.advance(by: .seconds(15))

        // then
        #expect(view.state == .ready)
    }

    @Test func 듣기를취소했을때_듣기시작을누르면_15초를새로세며듣는지() async {
        // given
        await open()
        await sleeper.advance(by: .seconds(10))
        await send(.cancelTapped)

        // when
        await send(.listenTapped)
        await sleeper.advance(by: .seconds(14))

        // then
        #expect(recognizer.recognizeCount == 2)
        #expect(view.state == .listening)
    }

    @Test func 듣는중일때_화면이떨어지면_듣기를멈추고입력도받지않는지() async {
        // given
        await open()

        // when
        parent.detach(router)
        await runUntil { recognizer.cancelCount == 1 }

        // then
        #expect(recognizer.cancelCount == 1)
        #expect(view.onAction == nil)
        #expect(view.state == .listening)
    }

    // MARK: - 인식 실패

    @Test(arguments: [
        (MusicRecognizerError.notFound, MusicRecognitionFailure.notFound),
        (.microphonePermissionDenied, .microphonePermissionDenied),
        (.networkFailed, .networkFailed),
    ])
    func 인식할수없을때_들으면_이유를구분해보이고검색하지않는지(
        reason: MusicRecognizerError, failure: MusicRecognitionFailure
    ) async {
        // given / when
        await open(hearing: .failure(reason))

        // then
        #expect(view.state == .failed(failure))
        #expect(searchCatalog.queries.isEmpty)
    }

    @Test func 인식기가스스로멈추면_듣기전상태로돌아가는지() async {
        // given / when
        await open(hearing: .failure(.cancelled))

        // then
        #expect(view.state == .ready)
    }

    @Test func 인식이실패했을때_15초가지나도_실패이유를그대로보이는지() async {
        // given
        await open(hearing: .failure(.microphonePermissionDenied))

        // when
        await sleeper.advance(by: .seconds(15))

        // then
        #expect(view.state == .failed(.microphonePermissionDenied))
    }

    @Test(arguments: [MusicRecognizerError.notFound, .microphonePermissionDenied, .networkFailed])
    func 인식이실패했을때_다시시도하면_처음부터다시듣는지(reason: MusicRecognizerError) async {
        // given
        await open(hearing: .failure(reason))
        recognizer.result = nil

        // when
        await send(.retryTapped)

        // then
        #expect(recognizer.recognizeCount == 2)
        #expect(view.state == .listening)
    }

    // MARK: - 카탈로그 검색

    @Test func 곡을인식했을때_검색이끝나면_곡후보만보이는지() async {
        // given / when
        await open(hearing: .success(alison))

        // then
        #expect(searchCatalog.queries == ["Alison Slowdive"])
        #expect(view.states == [.listening, .searching(alison), .found(alison, candidates: [candidate])])
    }

    @Test func 곡후보가보일때_15초가지나도_후보를그대로보이는지() async {
        // given
        await open(hearing: .success(alison))

        // when
        await sleeper.advance(by: .seconds(15))

        // then
        #expect(view.state == .found(alison, candidates: [candidate]))
    }

    @Test func 카탈로그에곡이없을때_인식하면_인식한곡과함께검색결과없음을보이는지() async {
        // given
        searchCatalog.result = .success(CatalogSearchResult(albums: [album]))

        // when
        await open(hearing: .success(alison))

        // then
        #expect(view.state == .failed(.notInCatalog(alison)))
    }

    @Test(arguments: [MusicCatalogError.unavailable, .malformedResponse])
    func 검색이실패할때_인식하면_네트워크실패를보이는지(error: MusicCatalogError) async {
        // given
        searchCatalog.result = .failure(error)

        // when
        await open(hearing: .success(alison))

        // then
        #expect(view.state == .failed(.networkFailed))
    }

    @Test func 검색이실패했을때_다시시도하면_다시듣지않고검색만하는지() async {
        // given
        searchCatalog.result = .failure(.unavailable)
        await open(hearing: .success(alison))
        searchCatalog.result = .success(CatalogSearchResult(tracks: [candidate]))

        // when
        await send(.retryTapped)

        // then
        #expect(recognizer.recognizeCount == 1)
        #expect(searchCatalog.queries == ["Alison Slowdive", "Alison Slowdive"])
        #expect(view.state == .found(alison, candidates: [candidate]))
    }

    // MARK: - 고르기

    @Test func 곡후보가보일때_곡을고르면_그곡으로새기록을열어달라고알리는지() async {
        // given
        await open(hearing: .success(alison))

        // when
        await send(.trackTapped(id: candidate.id))
        await runUntil { !listener.selectedTracks.isEmpty }

        // then
        #expect(listener.selectedTracks == [candidate])
        #expect(listener.openedItems.isEmpty)
    }

    @Test func 같은기록이있을때_곡을고르면_기존기록을열어달라고알리는지() async throws {
        // given
        let saved = ArchiveItem(
            id: ArchiveItemID("saved"), kind: .track, title: "Alison", artist: "Slowdive", genreIDs: ["shoegaze"],
            rating: 4, listenDate: utc(2026, 4, 1), albumTitle: "Souvlaki"
        )
        try await archive.add(saved)
        await open(hearing: .success(alison))

        // when
        await send(.trackTapped(id: candidate.id))
        await runUntil { !listener.openedItems.isEmpty }

        // then
        #expect(listener.openedItems == [saved])
        #expect(listener.selectedTracks.isEmpty)
    }

    @Test func 곡후보가보일때_다시듣기를누르면_새로듣는지() async {
        // given
        await open(hearing: .success(alison))
        recognizer.result = nil

        // when
        await send(.listenTapped)

        // then
        #expect(recognizer.recognizeCount == 2)
        #expect(view.state == .listening)
    }

    @Test func 뒤로가기를누르면_리스너에닫힘을알리는지() async {
        // given
        await open()

        // when
        await send(.closeTapped)

        // then
        #expect(listener.closeCount == 1)
    }
}
