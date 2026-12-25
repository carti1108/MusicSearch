import RIBs
import SharedAppRoot
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveInterface
import SharedFeatureGenreMapInterface
import SharedFeatureSearchInterface
import SharedGenreMapDomain
import SharedNetworkInfrastructure
import SharedNetworkTesting
import SharedSearchDomain
import SharedTimeTesting
import Testing

private let alison = makeItem(id: "alison", genreIDs: ["shoegaze"], listenDate: utc(2026, 4, 1))

/// 곡·앨범 검색이 같은 응답을 받아도 읽히도록 두 키를 함께 둔다(ADR-0025 백엔드 검색).
private let songJSON = """
{"tracks":[{"id":"101","title":"Alison","artist":"Slowdive","albumId":"55","albumTitle":"Souvlaki",
  "artworkUrl":"https://a/640.jpg","releaseDate":"1993-05-17"}],
 "albums":[]}
"""

/// Root 조립: 탭, 아카이브 화면 쌓기, 기록 모달, 장르 맵 연결(ARC-004, ARC-007, MAP-001, MAP-002).
@MainActor
final class RootRoutingTests {
    private let factory = FakeAppViewFactory()
    private var repository = InMemoryArchiveRepository()
    private var app: AppRoot<FakeAppViewFactory>?
    private let sleeper = ManualSleeper()
    private let playlistService = FakeMusicPlaylistService()

    private var root: FakeRootView { factory.root }

    private func start(
        items: [ArchiveItem] = [alison],
        backend: [Result<HTTPResponse, HTTPTransportError>] = [],
        iTunes: [Result<HTTPResponse, HTTPTransportError>] = []
    ) async {
        let (environment, repository) = makeEnvironment(
            items: items, backend: backend, iTunes: iTunes, playlistService: playlistService, sleeper: sleeper
        )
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

    private var editorState: ArchiveEditorViewState? { factory.editors.views.last?.state }

    @Test func 아카이브메인에서_추가를누르면_검색화면을아카이브탭위에쌓는지() async {
        // given
        await start()

        // when
        await archive(.addTapped)

        // then
        #expect(root.children(in: .stack(.archive)).count == 1)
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
        await start(backend: [response(200, songJSON), response(200, songJSON)])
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
        // 같은 기록은 곡의 앨범 이름까지 같아야 한다(ARC-003-A).
        let saved = ArchiveItem(
            id: ArchiveItemID("saved"), kind: .track, title: "Alison", artist: "Slowdive", genreIDs: ["shoegaze"],
            rating: 3, listenDate: utc(2026, 1, 1), albumTitle: "Souvlaki"
        )
        await start(items: [saved], backend: [response(200, songJSON), response(200, songJSON)])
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
        await start(items: [], backend: [response(200, songJSON), response(200, songJSON)])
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
        #expect(root.children(in: .stack(.archive)).count == 1)
    }

    @Test func 검색화면에서_뒤로가기를누르면_검색화면을빼는지() async {
        // given
        await start()
        await archive(.addTapped)

        // when
        await search(.closeTapped)

        // then
        #expect(root.children(in: .stack(.archive)).isEmpty)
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
        #expect(root.children(in: .stack(.archive)).count == 2)
        #expect(factory.folderDetails.views.count == 1)
    }

    @Test func 폴더상세가쌓여있을때_내보내면_플랫폼음악앱에플레이리스트를만드는지() async {
        // given
        await start(items: [makeItem(id: "alison", genreIDs: ["shoegaze"], platformIDs: ["spotify": "s1"])])
        await archive(.foldersTapped)
        await folders(.appeared)
        await folders(.folderTapped(.genre(id: "shoegaze")))
        await folderDetail(.appeared)

        // when
        await folderDetail(.exportTapped)

        // then
        #expect(playlistService.createdPlaylistNames.count == 1)
        #expect(playlistService.addedBatches == [["s1"]])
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
        #expect(root.children(in: .stack(.archive)).count == 1)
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
        #expect(root.children(in: .stack(.archive)).isEmpty)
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
        #expect(root.children(in: .stack(.archive)).count == 1)
    }

    @Test func 폴더만쌓여있을때_뒤로가기를누르면_맨위화면을빼는지() async {
        // given
        await start()
        await archive(.foldersTapped)

        // when
        let handled = app?.handleBackPress()

        // then
        #expect(handled == true)
        #expect(root.children(in: .stack(.archive)).isEmpty)
    }

    @Test func 설정에서_내체크리스트를누르면_체크리스트화면을모달로여는지() async {
        // given
        await start()

        // when
        factory.settings.views[0].onAction?(.checklistTapped)
        await runCurrent()

        // then
        #expect(factory.checklists.views.count == 1)
        #expect(root.children(in: .modal).count == 1)
    }

    @Test func 체크리스트화면이열려있을때_완료를누르면_모달을내리는지() async {
        // given
        await start()
        factory.settings.views[0].onAction?(.checklistTapped)
        await runCurrent()

        // when
        factory.checklists.views[0].onAction?(.closeTapped)
        await runCurrent()

        // then
        #expect(root.children(in: .modal).isEmpty)
    }

    @Test func 체크리스트화면이열려있을때_뒤로가기를누르면_모달을내리는지() async {
        // given
        await start()
        factory.settings.views[0].onAction?(.checklistTapped)
        await runCurrent()

        // when
        let handled = app?.handleBackPress()

        // then
        #expect(handled == true)
        #expect(root.children(in: .modal).isEmpty)
    }
}
