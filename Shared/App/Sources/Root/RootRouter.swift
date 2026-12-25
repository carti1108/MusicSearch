import RIBs
import SharedArchiveDomain
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveInterface
import SharedFeatureCrateInterface
import SharedFeatureDiggingInterface
import SharedFeatureGenreMapInterface
import SharedFeatureMusicRecognitionInterface
import SharedFeatureMyChecklistInterface
import SharedFeatureSearchInterface
import SharedFeatureSettingsInterface
import SharedFeatureStatsInterface

/// 루트가 붙이는 자식 화면의 Builder.
@MainActor
struct RootBuilders {
    let archive: any ArchiveBuildable
    let genreMap: any GenreMapBuildable
    let folders: any ArchiveFolderBuildable
    let folderDetail: any ArchiveFolderDetailBuildable
    let editor: any ArchiveEditorBuildable
    let search: any SearchBuildable
    let settings: any SettingsBuildable
    let checklist: any MyChecklistBuildable
    let stats: any StatsBuildable
    let digging: any DiggingBuildable
    let crate: any CrateBuildable
    /// 인식기가 없는 플랫폼에서는 nil(SRC-013-B).
    let musicRecognition: (any MusicRecognitionBuildable)?
}

/// 네 탭, 아카이브 탭 위에 쌓는 폴더·검색·음악 인식·디깅·크레이트 화면, 기록 화면·아티스트 기록 목록 모달을 붙이고 뗀다.
final class RootRouter<RootView: RootViewControllable>: LaunchRouter<RootInteractor, RootView>, RootRouting {
    private let builders: RootBuilders
    private var archive: (any ArchiveRouting)?
    private var genreMap: (any GenreMapRouting)?
    private var folders: (any ArchiveFolderRouting)?
    /// 아래에서 위 순서.
    private var folderDetails: [any ArchiveFolderDetailRouting] = []
    private var editor: (any ViewableRouting)?
    private var search: (any SearchRouting)?
    /// 검색 화면 위에 쌓은 음악 인식 화면(SRC-013).
    private var musicRecognition: (any ViewableRouting)?
    /// 디깅과 크레이트 화면. 아래에서 위 순서. 담은 곡에서 다시 디깅하면 계속 쌓인다(DIG-004-D).
    private var diggingScreens: [DiggingScreen] = []
    private var settings: (any ViewableRouting)?
    private var checklist: (any ViewableRouting)?
    private var stats: (any StatsRouting)?
    /// 통계 탭에서 연 아티스트 기록 목록 시트(ARC-024).
    private var artistFolder: (any ArchiveFolderDetailRouting)?

    init(interactor: RootInteractor, viewController: RootView, builders: RootBuilders) {
        self.builders = builders
        super.init(interactor: interactor, viewController: viewController)
        interactor.router = self
    }

    /// 체크리스트 → 기록 화면 → 아티스트 기록 목록 → 디깅·크레이트 맨 위 → 음악 인식 → 검색 → 쌓인 폴더 화면 맨 위 순서로 닫는다.
    override func handleBackPress() -> Bool {
        if checklist != nil {
            routeAwayFromMyChecklist()
            return true
        }
        if editor != nil {
            routeAwayFromEditor()
            return true
        }
        if artistFolder != nil {
            routeAwayFromTopFolderDetail()
            return true
        }
        if !diggingScreens.isEmpty {
            routeAwayFromTopDiggingScreen()
            return true
        }
        if musicRecognition != nil {
            routeAwayFromMusicRecognition()
            return true
        }
        if search != nil {
            routeAwayFromSearch()
            return true
        }
        if !folderDetails.isEmpty {
            routeAwayFromTopFolderDetail()
            return true
        }
        if folders != nil {
            routeAwayFromFolders()
            return true
        }
        return false
    }

    func attachTabs() {
        guard archive == nil, genreMap == nil else { return }
        let archive = builders.archive.build(listener: interactor)
        attach(archive, in: .tab(.archive))
        self.archive = archive
        let genreMap = builders.genreMap.build(listener: interactor)
        attach(genreMap, in: .tab(.genreMap))
        self.genreMap = genreMap
        let stats = builders.stats.build(listener: interactor)
        attach(stats, in: .tab(.stats))
        self.stats = stats
        let settings = builders.settings.build(listener: interactor)
        attach(settings, in: .tab(.settings))
        self.settings = settings
    }

    func routeToFolders() {
        guard folders == nil else { return }
        let child = builders.folders.build(listener: interactor)
        attach(child, in: .stack)
        folders = child
    }

    /// 폴더 위에 쌓인 상세까지 모두 뗀다.
    func routeAwayFromFolders() {
        while !folderDetails.isEmpty { routeAwayFromTopFolderDetail() }
        guard let child = folders else { return }
        detach(child)
        folders = nil
    }

    func routeToFolderDetail(_ folder: FolderItem) {
        let child = builders.folderDetail.build(listener: interactor, folder: folder)
        attach(child, in: .stack)
        folderDetails.append(child)
    }

    /// 아티스트 기록 목록 시트가 열려 있으면 그것부터 닫는다. 시트가 맨 위라 닫기는 시트에서 왔다.
    func routeAwayFromTopFolderDetail() {
        if let child = artistFolder {
            detach(child)
            artistFolder = nil
            return
        }
        guard let child = folderDetails.popLast() else { return }
        detach(child)
    }

    /// 통계 탭에서 아티스트 기록 목록을 시트로 연다(ARC-024). 이미 있으면 새로 열지 않는다.
    func routeToArtistFolder(_ folder: FolderItem) {
        guard artistFolder == nil else { return }
        let child = builders.folderDetail.build(listener: interactor, folder: folder, presentation: .sheet)
        attach(child, in: .modal)
        artistFolder = child
    }

    func selectArchiveTab() {
        viewController.select(.archive)
    }

    /// 곡·앨범 검색을 아카이브 탭 위에 쌓는다. 이미 있으면 새로 쌓지 않는다.
    func routeToSearch() {
        guard search == nil else { return }
        let child = builders.search.build(listener: interactor)
        attach(child, in: .stack)
        search = child
    }

    /// 검색 위에 쌓인 음악 인식 화면까지 뗀다.
    func routeAwayFromSearch() {
        routeAwayFromMusicRecognition()
        guard let child = search else { return }
        detach(child)
        search = nil
    }

    /// 음악 인식(SRC-013)을 검색 화면 위에 쌓는다. 인식기가 없거나 이미 있으면 아무 일도 하지 않는다.
    func routeToMusicRecognition() {
        guard musicRecognition == nil, let builder = builders.musicRecognition else { return }
        let child = builder.build(listener: interactor)
        attach(child, in: .stack)
        musicRecognition = child
    }

    func routeAwayFromMusicRecognition() {
        guard let child = musicRecognition else { return }
        detach(child)
        musicRecognition = nil
    }

    /// 디깅 화면(DIG-003)을 아카이브 탭 맨 위에 쌓는다. 통계나 지도에서 열었으면 아카이브 탭으로 옮긴다.
    /// 겹쳐 뜬 시트를 하나씩 내리면 앞 전환이 끝나기 전이라 아래 시트가 남을 수 있다.
    /// 탭을 먼저 옮겨 셸이 한꺼번에 내리게 하고, 떼는 순서도 아래 시트부터로 한다.
    /// 지도에서 새로 시작하면 열려 있던 디깅과 크레이트는 닫는다(MAP-002-F). 아카이브 탭이 가려져 있는 동안 빼서,
    /// 빼는 전환과 새 화면을 쌓는 전환이 겹치지 않게 한다.
    func routeToDigging(_ origin: DiggingOrigin) {
        if viewController.visibleTab == .genreMap { closeDiggingScreens() }
        viewController.select(.archive)
        genreMap?.dismissSheet()
        if artistFolder != nil { routeAwayFromTopFolderDetail() }
        routeAwayFromEditor()
        let child = builders.digging.build(listener: interactor, origin: origin)
        attach(child, in: .stack)
        diggingScreens.append(.digging(child, returnTab: origin.returnTab))
    }

    /// 크레이트(DIG-004)를 디깅 화면이나 아카이브 홈 위에 쌓는다. 맨 위에 이미 있으면 새로 쌓지 않는다.
    func routeToCrate() {
        if case .crate = diggingScreens.last { return }
        let child = builders.crate.build(listener: interactor)
        attach(child, in: .stack)
        diggingScreens.append(.crate(child))
    }

    func routeAwayFromTopDiggingScreen() {
        guard let screen = diggingScreens.popLast() else { return }
        // 떼는 전환이 돌아갈 탭을 가리지 않도록 탭을 먼저 옮긴다.
        if let tab = screen.returnTab { viewController.select(tab) }
        detach(screen.router)
    }

    /// 탭은 옮기지 않는다. 떼면서 각 화면이 듣던 곡을 멈춘다(COM-009-M).
    private func closeDiggingScreens() {
        while let screen = diggingScreens.popLast() { detach(screen.router) }
    }

    /// 아래에 쌓인 화면과 아카이브 홈의 곡 수까지 모두 맞춘다.
    func refreshAfterCrateChange() {
        archive?.refresh()
        refreshDiggingScreens()
    }

    private func refreshDiggingScreens() {
        diggingScreens.forEach { $0.refresh() }
    }

    /// 이미 열려 있으면 새로 열지 않는다.
    func routeToEditor(_ start: ArchiveEditorStart) {
        guard editor == nil else { return }
        let child = builders.editor.build(listener: interactor, start: start)
        attach(child, in: .modal)
        editor = child
    }

    func routeAwayFromEditor() {
        guard let child = editor else { return }
        detach(child)
        editor = nil
    }

    /// 설정 탭 위에 내 체크리스트(ARC-022)를 시트로 띄운다. 이미 있으면 새로 열지 않는다.
    func routeToMyChecklist() {
        guard checklist == nil else { return }
        let child = builders.checklist.build(listener: interactor)
        attach(child, in: .modal)
        checklist = child
    }

    func routeAwayFromMyChecklist() {
        guard let child = checklist else { return }
        detach(child)
        checklist = nil
    }

    /// 아카이브 탭으로 바꾸고, 쌓인 화면을 내린 뒤 그 장르로 거른다(MAP-001).
    /// 기록을 보이는 화면을 모두 다시 불러온다. 장르 맵은 저장한 세부장르를 내 영역으로 바꾼다(MAP-001).
    func refreshAfterSave() {
        archive?.refresh()
        folders?.refresh()
        folderDetails.forEach { $0.refresh() }
        artistFolder?.refresh()
        stats?.refresh()
        genreMap?.refresh()
        search?.refresh()
        refreshDiggingScreens()
    }

    private func attach(_ child: any ViewableRouting, in slot: RootSlot) {
        attachChild(child)
        viewController.show(child.viewControllable, in: slot)
    }

    private func detach(_ child: any ViewableRouting) {
        detachChild(child)
        viewController.hide(child.viewControllable)
    }
}

/// 디깅 흐름에서 쌓는 화면.
private enum DiggingScreen {
    /// `returnTab`은 닫을 때 돌아갈 탭. 아카이브 탭에 남으면 nil.
    case digging(any DiggingRouting, returnTab: RootTab?)
    case crate(any CrateRouting)

    var router: any ViewableRouting {
        switch self {
        case .digging(let router, _): router
        case .crate(let router): router
        }
    }

    var returnTab: RootTab? {
        switch self {
        case .digging(_, let tab): tab
        case .crate: nil
        }
    }

    @MainActor
    func refresh() {
        switch self {
        case .digging(let router, _): router.refresh()
        case .crate(let router): router.refresh()
        }
    }
}

private extension DiggingOrigin {
    /// 지도에서 고른 세부장르는 닫으면 지도로 돌아가 다른 장르를 고른다(MAP-002-F).
    var returnTab: RootTab? {
        switch self {
        case .genre: .genreMap
        case .record, .crateItem: nil
        }
    }
}
