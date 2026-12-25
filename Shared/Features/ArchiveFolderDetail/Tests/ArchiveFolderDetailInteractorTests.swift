import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureArchiveFolderDetail
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderDetailTesting
import SharedPresentationTesting
import SharedTimeTesting
import Testing

private let alison = makeItem(id: "alison", genreIDs: ["shoegaze"], listenDate: utc(2026, 4, 1))
private let only = makeItem(id: "only", genreIDs: ["shoegaze"], listenDate: utc(2026, 4, 2))
private let genreFolder = FolderItem(title: "shoegaze", subtitle: "2 곡", type: .genre(id: "shoegaze"))
private let yearFolder = FolderItem(title: "2026년 청취", subtitle: "2 곡", type: .listenYear(2026))
private let aprilFolder = FolderItem(title: "04월", subtitle: "2 곡", type: .listenMonth(year: 2026, month: 4))

/// 폴더 상세 화면(ARC-007, ARC-011, ARC-012, ARC-013, ARC-014).
@MainActor
final class ArchiveFolderDetailInteractorTests {
    private let repository: InMemoryArchiveRepository
    private let export = FakeExportPlaylistUseCase()
    private let check = StubCheckMusicAuthorizationUseCase(isAuthorized: true)
    private let musicApps = StubMusicAppPreference()
    private let views = FakeArchiveFolderDetailViewFactory()
    private let listener = FakeArchiveFolderDetailListener()
    private let parent = TestParentRouter()
    private var router: (any ArchiveFolderDetailRouting)?

    private var view: FakeArchiveFolderDetailView { views.views[0] }

    init() {
        repository = InMemoryArchiveRepository(items: [alison, only])
    }

    private func open(_ folder: FolderItem, items: [ArchiveItem]? = nil, authorizes: Bool = true) async {
        let repository = items.map { InMemoryArchiveRepository(items: $0) } ?? repository
        let dependency = FakeArchiveFolderDetailDependency(
            fetchFolderContentsUseCase: FetchFolderContentsUseCaseImpl(
                repository: repository, calendar: FixedOffsetArchiveCalendar(offsetSeconds: 9 * 3_600)
            ),
            exportPlaylistUseCase: export,
            checkMusicAuthorizationUseCase: check,
            authorizeMusicUseCase: StubAuthorizeMusicUseCase(check: check, succeeds: authorizes),
            musicAppPreference: musicApps
        )
        let router = ArchiveFolderDetailBuilder(dependency: dependency, viewFactory: views).build(listener: listener, folder: folder)
        parent.attach(router)
        self.router = router
        view.onAction?(.appeared)
        await runCurrent()
    }

    private func startExport() async {
        await open(genreFolder)
        view.onAction?(.exportTapped)
        await runCurrent()
    }

    @Test func 화면을그린뒤기록이추가됐을때_refresh하면_항목목록을다시그리는지() async throws {
        // given
        await open(genreFolder)
        let added = makeItem(id: "added", genreIDs: ["shoegaze"], listenDate: utc(2026, 4, 3))
        try await repository.add(added)

        // when
        router?.refresh()
        await runCurrent()

        // then
        #expect(view.state?.items?.contains(added) == true)
    }

    @Test func 장르폴더일때_화면이나타나면_폴더이름과항목목록을그리는지() async {
        // given / when
        await open(genreFolder)

        // then
        #expect(view.state == ArchiveFolderDetailViewState(title: "shoegaze", items: [alison, only]))
    }

    @Test func 연도폴더일때_화면이나타나면_하위월폴더를그리는지() async {
        // given / when
        await open(yearFolder)

        // then
        #expect(view.state == ArchiveFolderDetailViewState(title: "2026년 청취", folders: [aprilFolder]))
    }

    @Test func 하위폴더가보일때_폴더를누르면_리스너에그폴더를알리는지() async {
        // given
        await open(yearFolder)

        // when
        view.onAction?(.folderTapped(aprilFolder.type))

        // then
        #expect(listener.selectedFolders == [aprilFolder])
    }

    @Test func 항목이보일때_항목을누르면_리스너에그항목을알리는지() async {
        // given
        await open(genreFolder)

        // when
        view.onAction?(.itemTapped(id: only.id))

        // then
        #expect(listener.selectedItemIDs == [only.id])
    }

    @Test func 항목이없을때_내보내기를누르면_아무것도하지않는지() async {
        // given
        await open(yearFolder)

        // when
        view.onAction?(.exportTapped)
        await runCurrent()

        // then
        #expect(export.requests.isEmpty)
        #expect(view.state?.alert == nil)
    }

    @Test func 계정이연결되지않았을때_내보내기를누르면_연동필요알럿을띄우고내보내지않는지() async {
        // given
        check.isAuthorized = false
        await open(genreFolder)

        // when
        view.onAction?(.exportTapped)
        await runCurrent()

        // then
        #expect(view.state?.alert == .musicAccountRequired)
        #expect(export.requests.isEmpty)
    }

    @Test func 연동필요알럿이떠있을때_취소를누르면_알럿만닫는지() async {
        // given
        check.isAuthorized = false
        await open(genreFolder)
        view.onAction?(.exportTapped)

        // when
        view.onAction?(.alertCancelled)
        await runCurrent()

        // then
        #expect(view.state?.alert == nil)
        #expect(export.requests.isEmpty)
    }

    @Test func 연동필요알럿이떠있을때_로그인을누르면_인증후내보내기를시작하는지() async {
        // given
        check.isAuthorized = false
        await open(genreFolder)
        view.onAction?(.exportTapped)

        // when
        view.onAction?(.alertConfirmed)
        await runCurrent()

        // then
        #expect(view.state?.alert == nil)
        #expect(export.requests.count == 1)
    }

    @Test func 로그인이실패했을때_로그인을누르면_내보내지않는지() async {
        // given
        check.isAuthorized = false
        await open(genreFolder, authorizes: false)
        view.onAction?(.exportTapped)

        // when
        view.onAction?(.alertConfirmed)
        await runCurrent()

        // then
        #expect(view.state?.alert == nil)
        #expect(export.requests.isEmpty)
    }

    @Test func 계정이연결되지않았을때_항목이있는폴더를열면_로그인요구없이공유할글을주는지() async {
        // given
        check.isAuthorized = false

        // when
        await open(genreFolder)

        // then
        #expect(view.state?.shareText == """
        title-alison - artist https://open.spotify.com/search/title-alison%20artist
        title-only - artist https://open.spotify.com/search/title-only%20artist
        """)
        #expect(view.state?.alert == nil)
        #expect(export.requests.isEmpty)
    }

    @Test func 하위폴더만있을때_폴더를열면_공유할글이없는지() async {
        // given / when
        await open(yearFolder)

        // then
        #expect(view.state?.shareText == nil)
    }

    @Test func 빈폴더일때_폴더를열면_공유할글이없는지() async {
        // given / when
        await open(genreFolder, items: [])

        // then
        #expect(view.state?.items == [])
        #expect(view.state?.shareText == nil)
    }

    @Test func 화면을그린뒤설정에서앱을바꿨을때_다시나타나면_바뀐앱의링크로공유할글을주는지() async {
        // given
        await open(genreFolder, items: [alison])
        musicApps.select(.appleMusic)

        // when
        view.onAction?(.appeared)
        await runCurrent()

        // then
        #expect(view.state?.shareText == "title-alison - artist https://music.apple.com/search?term=title-alison%20artist")
    }

    @Test func 계정이연결됐을때_내보내기를누르면_폴더이름으로플레이리스트를만들고진행상태를그리는지() async {
        // given
        await startExport()
        let progress = ExportProgress(totalCount: 2, currentCount: 1)

        // when
        export.send(progress)
        await runCurrent()

        // then
        #expect(export.requests == [.init(itemIDs: [alison.id, only.id], playlistName: "MusicSearch Archive - shoegaze")])
        #expect(view.state?.export == .exporting(progress))
    }

    @Test func 내보내는중일때_완료진행이오면_성공실패건수로완료알럿을띄우는지() async {
        // given
        await startExport()

        // when
        export.send(ExportProgress(
            totalCount: 2, currentCount: 2,
            failures: [ExportFailure(itemID: only.id, error: .trackNotFound)], isComplete: true
        ))
        await runCurrent()

        // then
        #expect(view.state?.export == .completed(successCount: 1, failedCount: 1))
        #expect(view.state?.alert == .exportCompleted(successCount: 1, failedCount: 1))
        #expect(view.state?.alert?.message == "성공: 1곡, 실패: 1곡")
    }

    @Test func 완료알럿이떠있을때_확인을누르면_대기상태로돌아가는지() async {
        // given
        await startExport()
        export.send(ExportProgress(totalCount: 2, currentCount: 2, isComplete: true))
        await runCurrent()

        // when
        view.onAction?(.alertConfirmed)

        // then
        #expect(view.state?.export == .idle)
        #expect(view.state?.alert == nil)
    }

    @Test(arguments: [ExportError.playlistCreationFailed, .unauthenticated])
    func 내보내는중일때_작업전체를멈춘오류가오면_완료대신실패알럿을띄우는지(error: ExportError) async {
        // given
        await startExport()

        // when
        export.send(ExportProgress(totalCount: 2, currentCount: 0, isComplete: true, fatalError: error))
        await runCurrent()

        // then
        #expect(view.state?.export == .idle)
        #expect(view.state?.alert?.title == "내보내기 실패")
        #expect(view.state?.alert?.message == "플레이리스트를 만들지 못했습니다. 잠시 후 다시 시도해 주세요.")
        #expect(view.state?.alert?.confirmTitle == "확인")
        #expect(view.state?.alert?.cancelTitle == nil)
    }

    @Test func 실패알럿이떠있을때_확인을누르면_알럿을닫는지() async throws {
        // given
        await startExport()
        export.send(ExportProgress(totalCount: 2, currentCount: 0, isComplete: true, fatalError: .playlistCreationFailed))
        await runCurrent()
        try #require(view.state?.alert?.title == "내보내기 실패")

        // when
        view.onAction?(.alertConfirmed)

        // then
        #expect(view.state?.export == .idle)
        #expect(view.state?.alert == nil)
    }

    @Test func 내보내는중일때_닫기를누르면_내보내기를취소하고리스너에닫기를알리는지() async {
        // given
        await startExport()

        // when
        view.onAction?(.closeTapped)
        await runCurrent()

        // then
        #expect(export.isTerminated)
        #expect(listener.closeCount == 1)
    }
}
