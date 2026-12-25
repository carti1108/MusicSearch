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

/// 네 탭, 아카이브 탭 위에 쌓는 폴더·검색·음악 인식 화면, 보이는 탭 위에 쌓는 디깅·크레이트 화면, 모달을 붙이고 뗀다.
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
    /// 탭마다 쌓인 디깅과 크레이트 화면. 아래에서 위 순서. 담은 곡에서 다시 디깅하면 계속 쌓인다(DIG-004-D).
    private var diggingScreens: [RootTab: [DiggingScreen]] = [:]
    /// 화면은 부모를 약하게 잡으므로 여기서 들고 있는다.
    private let diggingListeners: [RootTab: DiggingTabListener]
    private var settings: (any ViewableRouting)?
    private var checklist: (any ViewableRouting)?
    private var stats: (any StatsRouting)?
    /// 통계 탭에서 연 아티스트 기록 목록 시트(ARC-024).
    private var artistFolder: (any ArchiveFolderDetailRouting)?

    init(interactor: RootInteractor, viewController: RootView, builders: RootBuilders) {
        self.builders = builders
        diggingListeners = Dictionary(uniqueKeysWithValues: RootTab.allCases.map { tab in
            (tab, DiggingTabListener(tab: tab, interactor: interactor))
        })
        super.init(interactor: interactor, viewController: viewController)
        interactor.router = self
    }

    /// 모달(체크리스트 → 기록 화면 → 아티스트 기록 목록)을 먼저 닫고, 없으면 보이는 탭의 맨 위 화면을 닫는다.
    /// 다른 탭에 쌓인 화면은 건드리지 않는다.
    override func handleBackPress() -> Bool {
        if closeTopModal() { return true }
        let tab = viewController.visibleTab
        if diggingScreens[tab]?.isEmpty == false {
            routeAwayFromTopDiggingScreen(in: tab)
            return true
        }
        return tab == .archive && closeTopArchiveScreen()
    }

    private func closeTopModal() -> Bool {
        if checklist != nil {
            routeAwayFromMyChecklist()
        } else if editor != nil {
            routeAwayFromEditor()
        } else if artistFolder != nil {
            routeAwayFromTopFolderDetail()
        } else {
            return false
        }
        return true
    }

    /// 음악 인식 → 검색 → 폴더 상세 → 폴더 순서. 디깅·크레이트는 늘 이 화면들 위에 있다.
    private func closeTopArchiveScreen() -> Bool {
        if musicRecognition != nil {
            routeAwayFromMusicRecognition()
        } else if search != nil {
            routeAwayFromSearch()
        } else if !folderDetails.isEmpty {
            routeAwayFromTopFolderDetail()
        } else if folders != nil {
            routeAwayFromFolders()
        } else {
            return false
        }
        return true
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
        attach(child, in: .stack(.archive))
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
        attach(child, in: .stack(.archive))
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
        attach(child, in: .stack(.archive))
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
        attach(child, in: .stack(.archive))
        musicRecognition = child
    }

    func routeAwayFromMusicRecognition() {
        guard let child = musicRecognition else { return }
        detach(child)
        musicRecognition = nil
    }

    /// 디깅 화면(DIG-003)을 보이는 탭의 맨 위에 쌓는다. 탭은 옮기지 않는다.
    /// 기록이나 세부장르에서 새로 시작하면 그 탭의 디깅과 크레이트를 새 화면으로 바꾼다. 다른 탭의 화면은 두고 미리듣기만 멈춘다(DIG-003-K).
    /// 겹쳐 뜬 시트를 하나씩 내리면 앞 전환이 끝나기 전이라 아래 시트가 남을 수 있다.
    /// 셸이 먼저 한꺼번에 내리게 하고, 떼는 순서도 아래 시트부터로 한다.
    func routeToDigging(_ origin: DiggingOrigin) {
        let tab = viewController.visibleTab
        var replaced: (any ViewControllable)?
        if origin.startsNewDigging {
            replaced = detachDiggingScreens(in: tab)
            diggingScreens.values.joined().forEach { $0.stopPreview() }
        }
        viewController.dismissSheets()
        if tab == .genreMap { genreMap?.dismissSheet() }
        if artistFolder != nil { routeAwayFromTopFolderDetail() }
        routeAwayFromEditor()
        push(.digging(builders.digging.build(listener: diggingListener(for: tab), origin: origin)), in: tab, replacing: replaced)
    }

    /// 크레이트(DIG-004)를 보이는 탭의 디깅 화면이나 아카이브 홈 위에 쌓는다. 그 탭 맨 위에 이미 있으면 새로 쌓지 않는다.
    func routeToCrate() {
        let tab = viewController.visibleTab
        if case .crate = diggingScreens[tab]?.last { return }
        push(.crate(builders.crate.build(listener: diggingListener(for: tab))), in: tab)
    }

    /// 탭마다 생성할 때 만들어 둔다.
    private func diggingListener(for tab: RootTab) -> DiggingTabListener {
        guard let listener = diggingListeners[tab] else { preconditionFailure("디깅 리스너가 없는 탭: \(tab)") }
        return listener
    }

    func routeAwayFromTopDiggingScreen(in tab: RootTab) {
        guard let screen = diggingScreens[tab]?.popLast() else { return }
        detach(screen.router)
    }

    /// 셸은 쌓기 전에 쓸기로 빠진 화면을 알린다. 그 알림이 새 화면을 떼지 않게 화면을 보인 뒤에 목록에 넣는다.
    private func push(_ screen: DiggingScreen, in tab: RootTab, replacing old: (any ViewControllable)? = nil) {
        if let old {
            attachChild(screen.router)
            viewController.replace(old, with: screen.router.viewControllable, in: tab)
        } else {
            attach(screen.router, in: .stack(tab))
        }
        diggingScreens[tab, default: []].append(screen)
    }

    /// 그 탭의 디깅·크레이트를 떼고, 새 화면으로 바꾸도록 맨 아래 화면을 돌려준다. 화면은 `replace`가 뺀다.
    private func detachDiggingScreens(in tab: RootTab) -> (any ViewControllable)? {
        guard let screens = diggingScreens.removeValue(forKey: tab) else { return nil }
        for screen in screens.reversed() { detachChild(screen.router) }
        return screens.first?.router.viewControllable
    }

    /// 모든 탭에 쌓인 화면과 아카이브 홈의 곡 수까지 맞춘다.
    func refreshAfterCrateChange() {
        archive?.refresh()
        refreshDiggingScreens()
    }

    private func refreshDiggingScreens() {
        diggingScreens.values.joined().forEach { $0.refresh() }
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
    case digging(any DiggingRouting)
    case crate(any CrateRouting)

    var router: any ViewableRouting {
        switch self {
        case .digging(let router): router
        case .crate(let router): router
        }
    }

    @MainActor
    func refresh() {
        switch self {
        case .digging(let router): router.refresh()
        case .crate(let router): router.refresh()
        }
    }

    @MainActor
    func stopPreview() {
        switch self {
        case .digging(let router): router.stopPreview()
        case .crate(let router): router.stopPreview()
        }
    }
}

private extension DiggingOrigin {
    /// 크레이트에 담은 곡에서 이어 디깅하면 쌓인 화면을 그대로 두고 그 위에 쌓는다(DIG-004-D).
    var startsNewDigging: Bool {
        switch self {
        case .record, .genre: true
        case .crateItem: false
        }
    }
}
