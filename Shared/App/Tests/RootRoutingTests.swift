import RIBs
import SharedAppRoot
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveInterface
import SharedFeatureGenreCrateInterface
import SharedFeatureGenreMapInterface
import SharedFeatureSearchInterface
import SharedGenreMapDomain
import SharedNetworkInfrastructure
import SharedNetworkTesting
import SharedSearchDomain
import SharedTimeTesting
import Testing

private let alison = makeItem(id: "alison", genreIDs: ["shoegaze"], listenDate: utc(2026, 4, 1))

private let songJSON = """
{"resultCount":1,"results":[
 {"wrapperType":"track","kind":"song","trackId":101,"collectionId":55,"trackName":"Alison","artistName":"Slowdive",
  "collectionName":"Souvlaki","artworkUrl100":"https://a/100.jpg","releaseDate":"1993-06-01T07:00:00Z"}
]}
"""

private let crateJSON = """
{"genre":{"id":"dream-pop","displayName":"Dream Pop"},
"albums":[{"id":"al1","title":"Loveless","artist":"My Bloody Valentine","imageUrl":"https://i/al1.jpg"}],
"tracks":[{"id":"t1","title":"Polaroid","artist":"Lush","imageUrl":"https://i/t1.jpg","albumTitle":"Spooky"}]}
"""

/// Root 조립: 탭, 아카이브 화면 쌓기, 기록 모달, 장르 맵 연결(ARC-004, ARC-007, MAP-001, MAP-002).
@MainActor
final class RootRoutingTests {
    private let factory = FakeAppViewFactory()
    private var repository = InMemoryArchiveRepository()
    private var app: AppRoot<FakeAppViewFactory>?
    private let sleeper = ManualSleeper()

    private var root: FakeRootView { factory.root }

    private func start(
        items: [ArchiveItem] = [alison],
        backend: [Result<HTTPResponse, HTTPTransportError>] = [],
        iTunes: [Result<HTTPResponse, HTTPTransportError>] = []
    ) async {
        let (environment, repository) = makeEnvironment(items: items, backend: backend, iTunes: iTunes, sleeper: sleeper)
        self.repository = repository
        let app = AppRoot(viewFactory: factory, environment: environment)
        app.start(host: FakeHost())
        self.app = app
        await archive(.appeared)
    }

    private func archive(_ action: ArchiveViewAction) async {
        factory.archive.views[0].onAction?(action)
        await runCurrent()
    }

    private func folders(_ action: ArchiveFolderViewAction) async {
        factory.folders.views.last?.onAction?(action)
        await runCurrent()
    }

    private func folderDetail(_ action: ArchiveFolderDetailViewAction) async {
        factory.folderDetails.views.last?.onAction?(action)
        await runCurrent()
    }

    private func search(_ action: SearchViewAction) async {
        factory.searches.views.last?.onAction?(action)
        await runCurrent()
    }

    private func editor(_ action: ArchiveEditorViewAction) async {
        factory.editors.views.last?.onAction?(action)
        await runCurrent()
    }

    private func genreMap(_ action: GenreMapViewAction) async {
        factory.genreMaps.views[0].onAction?(action)
        await runCurrent()
    }

    private func crate(_ action: GenreCrateViewAction) async {
        factory.crates.views.last?.onAction?(action)
        await runCurrent()
    }

    private var editorState: ArchiveEditorViewState? { factory.editors.views.last?.state }

    @Test func 아카이브메인에서_추가를누르면_검색화면을아카이브탭위에쌓는지() async {
        // given
        await start()

        // when
        await archive(.addTapped)

        // then
        #expect(root.children(in: .stack).count == 1)
        #expect(factory.searches.views.count == 1)
        #expect(root.children(in: .modal).isEmpty)
    }

    @Test func 검색화면에서_직접입력을누르면_빈새기록화면을모달로여는지() async {
        // given
        await start()
        await archive(.addTapped)

        // when
        await search(.manualEntryTapped)
        await editor(.appeared)

        // then
        #expect(root.children(in: .modal).count == 1)
        #expect(editorState?.screenTitle == "새 기록 추가")
        #expect(editorState?.draft.title == "")
    }

    @Test func 검색화면에서_곡을고르면_그곡으로채운기록화면을모달로여는지() async {
        // given
        await start(iTunes: [response(200, songJSON), response(200, songJSON)])
        await archive(.addTapped)
        await search(.queryChanged("alison"))
        await sleeper.advance(by: .milliseconds(500))
        await runCurrent()
        let trackID = factory.searches.views.last?.state?.tracks.first?.id

        // when
        if let trackID { await search(.trackTapped(id: trackID)) }
        await editor(.appeared)

        // then
        #expect(root.children(in: .modal).count == 1)
        #expect(editorState?.draft.title == "Alison")
        #expect(editorState?.draft.artist == "Slowdive")
    }

    private func searchAlison() async -> CatalogTrack? {
        await archive(.addTapped)
        await search(.queryChanged("alison"))
        await sleeper.advance(by: .milliseconds(500))
        await runCurrent()
        return factory.searches.views.last?.state?.tracks.first
    }

    @Test func 검색화면에서_이미기록한곡을고르면_그기록수정화면을여는지() async throws {
        // given
        let saved = makeItem(id: "saved", title: "Alison", artist: "Slowdive", genreIDs: ["shoegaze"])
        await start(items: [saved], iTunes: [response(200, songJSON), response(200, songJSON)])
        let track = try #require(await searchAlison())

        // when
        await search(.trackTapped(id: track.id))
        await editor(.appeared)

        // then
        #expect(editorState?.screenTitle == "기록 수정")
        #expect(editorState?.draft.editingID == saved.id)
    }

    @Test func 검색에서연새기록을저장하면_그검색결과하트를채우는지() async throws {
        // given
        await start(items: [], iTunes: [response(200, songJSON), response(200, songJSON)])
        let track = try #require(await searchAlison())
        await search(.trackTapped(id: track.id))
        await editor(.appeared)
        await editor(.genreAdded(id: "shoegaze"))

        // when
        await editor(.saveTapped)

        // then
        #expect(factory.searches.views.last?.state?.savedResultIDs == [track.id])
    }

    @Test func 검색에서연기록을저장하면_기록화면만내리고검색화면은남는지() async {
        // given
        await start()
        await archive(.addTapped)
        await search(.manualEntryTapped)
        await editor(.appeared)
        await editor(.titleChanged("Alison"))
        await editor(.artistChanged("Slowdive"))
        await editor(.genreAdded(id: "shoegaze"))

        // when
        await editor(.saveTapped)

        // then
        #expect(root.children(in: .modal).isEmpty)
        #expect(root.children(in: .stack).count == 1)
    }

    @Test func 검색화면에서_뒤로가기를누르면_검색화면을빼는지() async {
        // given
        await start()
        await archive(.addTapped)

        // when
        await search(.closeTapped)

        // then
        #expect(root.children(in: .stack).isEmpty)
    }

    @Test func 아카이브메인에서_항목을고르면_그항목수정화면을여는지() async {
        // given
        await start()

        // when
        await archive(.itemTapped(id: alison.id))
        await editor(.appeared)

        // then
        #expect(root.children(in: .modal).count == 1)
        #expect(editorState?.draft.editingID == alison.id)
    }

    @Test func 기록화면이열려있을때_직접입력을다시누르면_하나만여는지() async {
        // given
        await start()
        await archive(.addTapped)
        await search(.manualEntryTapped)

        // when
        await search(.manualEntryTapped)

        // then
        #expect(factory.editors.views.count == 1)
    }

    @Test func 기록화면이열려있을때_닫기를누르면_모달을내리는지() async {
        // given
        await start()
        await archive(.itemTapped(id: alison.id))

        // when
        await editor(.closeTapped)

        // then
        #expect(root.children(in: .modal).isEmpty)
    }

    @Test func 수정화면에서_저장하면_모달을내리고아카이브목록을다시그리는지() async {
        // given
        await start()
        await archive(.itemTapped(id: alison.id))
        await editor(.appeared)
        await editor(.titleChanged("Alison (Remaster)"))

        // when
        await editor(.saveTapped)

        // then
        #expect(root.children(in: .modal).isEmpty)
        #expect(factory.archive.views[0].state?.items.map(\.title) == ["Alison (Remaster)"])
    }

    @Test func 새기록을저장하면_장르맵이그세부장르를내영역으로다시판정하는지() async {
        // given
        await start(items: [])
        await genreMap(.appeared)
        await archive(.addTapped)
        await search(.manualEntryTapped)
        await editor(.appeared)
        await editor(.titleChanged("Polaroid"))
        await editor(.artistChanged("Lush"))
        await editor(.genreAdded(id: "dream-pop"))

        // when
        await editor(.saveTapped)

        // then
        let tier = factory.genreMaps.views[0].state?.genres.first { $0.node.id == "dream-pop" }?.tier
        #expect(tier == .mine(itemCount: 1))
    }

    @Test func 폴더를열고하위폴더를고르면_아카이브탭위에폴더와상세를차례로쌓는지() async {
        // given
        await start()
        await archive(.foldersTapped)
        await folders(.appeared)

        // when
        await folders(.folderTapped(.genre(id: "shoegaze")))

        // then
        #expect(root.children(in: .stack).count == 2)
        #expect(factory.folderDetails.views.count == 1)
    }

    @Test func 폴더상세가쌓여있을때_상세를닫으면_맨위하나만빼는지() async {
        // given
        await start()
        await archive(.foldersTapped)
        await folders(.appeared)
        await folders(.folderTapped(.genre(id: "shoegaze")))

        // when
        await folderDetail(.closeTapped)

        // then
        #expect(root.children(in: .stack).count == 1)
    }

    @Test func 폴더상세가쌓여있을때_폴더화면을닫으면_쌓인화면을모두빼는지() async {
        // given
        await start()
        await archive(.foldersTapped)
        await folders(.appeared)
        await folders(.folderTapped(.genre(id: "shoegaze")))

        // when
        await folders(.closeTapped)

        // then
        #expect(root.children(in: .stack).isEmpty)
    }

    @Test func 폴더상세에서_항목을고르면_그항목수정화면을여는지() async {
        // given
        await start()
        await archive(.foldersTapped)
        await folders(.appeared)
        await folders(.folderTapped(.genre(id: "shoegaze")))
        await folderDetail(.appeared)

        // when
        await folderDetail(.itemTapped(id: alison.id))
        await editor(.appeared)

        // then
        #expect(editorState?.draft.editingID == alison.id)
    }

    @Test func 장르맵내영역시트에서_저장한기록을누르면_그기록수정화면을모달로여는지() async {
        // given
        await start()
        await genreMap(.appeared)
        await genreMap(.genreTapped(id: "shoegaze"))

        // when
        await genreMap(.archiveItemTapped(id: alison.id))
        await editor(.appeared)

        // then
        #expect(root.children(in: .modal).count == 1)
        #expect(editorState?.draft.editingID == alison.id)
    }

    @Test func 크레이트에서곡에하트를누르면_기록화면없이저장하고장르맵이그세부장르를내영역으로바꾸는지() async {
        // given: 장르 맵 요청은 실패해 내장 노드로, 크레이트 요청은 응답으로
        await start(items: [], backend: [.failure(.unreachable), response(200, crateJSON)])
        await genreMap(.appeared)
        await genreMap(.genreTapped(id: "dream-pop"))
        await genreMap(.crateTapped)
        await crate(.appeared)

        // when
        await crate(.likeTapped(id: "t1"))

        // then
        let tier = factory.genreMaps.views[0].state?.genres.first { $0.node.id == "dream-pop" }?.tier
        #expect(tier == .mine(itemCount: 1))
        #expect(factory.editors.views.isEmpty)
    }

    @Test func 폴더위에기록화면이열려있을때_뒤로가기를누르면_기록화면부터닫는지() async {
        // given
        await start()
        await archive(.foldersTapped)
        await archive(.itemTapped(id: alison.id))

        // when
        let handled = app?.handleBackPress()

        // then
        #expect(handled == true)
        #expect(root.children(in: .modal).isEmpty)
        #expect(root.children(in: .stack).count == 1)
    }

    @Test func 폴더만쌓여있을때_뒤로가기를누르면_맨위화면을빼는지() async {
        // given
        await start()
        await archive(.foldersTapped)

        // when
        let handled = app?.handleBackPress()

        // then
        #expect(handled == true)
        #expect(root.children(in: .stack).isEmpty)
    }
}
