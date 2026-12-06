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
import SharedGenreMapDomain
import SharedNetworkInfrastructure
import SharedNetworkTesting
import SharedTimeTesting
import Testing

private let alison = makeItem(id: "alison", genreIDs: ["shoegaze"], listenDate: utc(2026, 4, 1))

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

    private var root: FakeRootView { factory.root }

    private func start(items: [ArchiveItem] = [alison], backend: [Result<HTTPResponse, HTTPTransportError>] = []) async {
        let (environment, repository) = makeEnvironment(items: items, backend: backend)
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

    @Test func 아카이브메인에서_추가를누르면_새기록화면을모달로여는지() async {
        // given
        await start()

        // when
        await archive(.addTapped)
        await editor(.appeared)

        // then
        #expect(root.children(in: .modal).count == 1)
        #expect(editorState?.screenTitle == "새 기록 추가")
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

    @Test func 기록화면이열려있을때_추가를다시누르면_하나만여는지() async {
        // given
        await start()
        await archive(.addTapped)

        // when
        await archive(.addTapped)

        // then
        #expect(factory.editors.views.count == 1)
    }

    @Test func 기록화면이열려있을때_닫기를누르면_모달을내리는지() async {
        // given
        await start()
        await archive(.addTapped)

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
        await editor(.appeared)
        await editor(.titleChanged("Polaroid"))
        await editor(.artistChanged("Lush"))
        await editor(.genreAdded(id: "dream-pop"))

        // when
        await editor(.saveTapped)

        // then
        let tier = factory.genreMaps.views[0].state?.genres.first { $0.node.id == "dream-pop" }?.tier
        #expect(tier == .mine(itemCount: 1, anchorCount: 0))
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

    @Test func 장르맵내영역시트에서_아카이브에서보기를누르면_아카이브탭으로바꾸고그장르로거르는지() async {
        // given
        await start()
        await archive(.foldersTapped)
        await genreMap(.appeared)
        await genreMap(.genreTapped(id: "shoegaze"))

        // when
        await genreMap(.archiveFilterTapped)

        // then
        #expect(root.selectedTab == .archive)
        #expect(root.children(in: .stack).isEmpty)
        #expect(factory.archive.views[0].state?.filter == ArchiveListFilter(genreIDs: ["shoegaze"]))
    }

    @Test func 크레이트에서곡을아카이브하면_세부장르와작품정보를미리채운기록화면을여는지() async {
        // given: 장르 맵 요청은 실패해 내장 노드로, 크레이트 요청은 응답으로
        await start(backend: [.failure(.unreachable), response(200, crateJSON)])
        await genreMap(.appeared)
        await genreMap(.genreTapped(id: "dream-pop"))
        await genreMap(.crateTapped)
        await crate(.appeared)

        // when
        await crate(.archiveTrackTapped(id: "t1"))
        await editor(.appeared)

        // then
        #expect(root.children(in: .modal).count == 1)
        #expect(editorState?.draft.kind == .track)
        #expect(editorState?.draft.title == "Polaroid")
        #expect(editorState?.draft.artist == "Lush")
        #expect(editorState?.draft.albumTitle == "Spooky")
        #expect(editorState?.draft.artworkURL == "https://i/t1.jpg")
        #expect(editorState?.draft.genreIDs == ["dream-pop"])
    }

    @Test func 크레이트에서앨범을아카이브하면_앨범으로미리채운기록화면을여는지() async {
        // given
        await start(backend: [.failure(.unreachable), response(200, crateJSON)])
        await genreMap(.appeared)
        await genreMap(.genreTapped(id: "dream-pop"))
        await genreMap(.crateTapped)
        await crate(.appeared)

        // when
        await crate(.archiveAlbumTapped(id: "al1"))
        await editor(.appeared)

        // then
        #expect(editorState?.draft.kind == .album)
        #expect(editorState?.draft.title == "Loveless")
        #expect(editorState?.draft.albumTitle == "Loveless")
        #expect(editorState?.draft.genreIDs == ["dream-pop"])
    }

    @Test func 폴더위에기록화면이열려있을때_뒤로가기를누르면_기록화면부터닫는지() async {
        // given
        await start()
        await archive(.foldersTapped)
        await archive(.addTapped)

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
