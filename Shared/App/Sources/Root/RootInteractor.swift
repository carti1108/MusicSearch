import RIBs
import SharedArchiveDomain
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveInterface
import SharedFeatureGenreMapInterface
import SharedFeatureSearchInterface
import SharedFeatureMusicRecognitionInterface
import SharedFeatureMyChecklistInterface
import SharedFeatureSettingsInterface
import SharedFeatureStatsInterface
import SharedSearchDomain

@MainActor
protocol RootRouting: AnyObject {
    func attachTabs()
    func routeToFolders()
    func routeAwayFromFolders()
    func routeToFolderDetail(_ folder: FolderItem)
    func routeAwayFromTopFolderDetail()
    func routeToSearch()
    func routeAwayFromSearch()
    func routeToMusicRecognition()
    func routeAwayFromMusicRecognition()
    func routeToEditor(_ start: ArchiveEditorStart)
    func routeAwayFromEditor()
    func refreshAfterSave()
    func routeToMyChecklist()
    func routeAwayFromMyChecklist()
    func routeToArtistFolder(_ folder: FolderItem)
    func selectArchiveTab()
}

/// 자식 화면의 요청을 화면 이동으로 바꾼다(ARC-004, ARC-007, ARC-020, MAP-001, MAP-002).
final class RootInteractor: Interactor,
    ArchiveListener, ArchiveFolderListener, ArchiveFolderDetailListener, ArchiveEditorListener, GenreMapListener, SearchListener,
    SettingsListener, MyChecklistListener, StatsListener, MusicRecognitionListener
{
    weak var router: (any RootRouting)?

    override func didBecomeActive() {
        router?.attachTabs()
    }

    // MARK: - 아카이브 메인

    /// 먼저 곡·앨범을 찾고, 고르면 기록 시트를 연다.
    func didTapAdd() { router?.routeToSearch() }

    /// 보관함 내 검색(ARC-010 300ms)은 화면이 아직 없다.
    func didTapSearch() {}

    func didTapFolders() { router?.routeToFolders() }

    /// 메인과 폴더 상세가 함께 쓴다.
    func didSelectItem(_ item: ArchiveItem) { router?.routeToEditor(.edit(item)) }

    // MARK: - 폴더

    /// 폴더 화면과 폴더 상세(하위 폴더)가 함께 쓴다.
    func didSelectFolder(_ folder: FolderItem) { router?.routeToFolderDetail(folder) }

    func didCloseFolders() { router?.routeAwayFromFolders() }

    func didCloseFolderDetail() { router?.routeAwayFromTopFolderDetail() }

    // MARK: - 곡·앨범 검색

    /// 검색 화면과 음악 인식 화면이 함께 쓴다.
    func didSelectTrack(_ track: CatalogTrack) { router?.routeToEditor(.searchedTrack(track)) }

    func didSelectAlbum(_ album: CatalogAlbum) { router?.routeToEditor(.searchedAlbum(album)) }

    func didRequestManualEntry() { router?.routeToEditor(.new) }

    func didRequestMusicRecognition() { router?.routeToMusicRecognition() }

    /// 이미 아카이브에 있는 결과는 그 기록을 연다(ARC-003-B, D). 검색 화면과 음악 인식 화면이 함께 쓴다.
    func didSelectExistingRecord(_ item: ArchiveItem) { router?.routeToEditor(.edit(item)) }

    func didCloseSearch() { router?.routeAwayFromSearch() }

    // MARK: - 음악 인식

    func didCloseMusicRecognition() { router?.routeAwayFromMusicRecognition() }

    // MARK: - 기록 화면

    /// 저장하면 기록 시트만 내린다. 검색·음악 인식에서 열었으면 그 화면에 남아 이어서 기록할 수 있다.

    func didSaveArchiveItem(_ item: ArchiveItem) {
        router?.routeAwayFromEditor()
        router?.refreshAfterSave()
    }

    func didCloseArchiveEditor() { router?.routeAwayFromEditor() }

    /// 기록 시트에서 지우면 시트를 내리고 기록을 보이는 화면을 다시 불러온다(ARC-004).
    func didDeleteArchiveItem(_ id: ArchiveItemID) {
        router?.routeAwayFromEditor()
        router?.refreshAfterSave()
    }

    // MARK: - 장르 맵

    func didRequestEditArchiveItem(_ item: ArchiveItem) { router?.routeToEditor(.edit(item)) }

    /// 크레이트·검색 결과 하트는 기록 화면 없이 저장한다. 기록을 보이는 화면만 다시 불러온다(MAP-002, ARC-003-D).
    func didChangeArchive() { router?.refreshAfterSave() }

    // MARK: - 설정

    func didTapMyChecklist() { router?.routeToMyChecklist() }

    func didCloseMyChecklist() { router?.routeAwayFromMyChecklist() }

    // MARK: - 통계

    func didSelectArtistFolder(_ folder: FolderItem) { router?.routeToArtistFolder(folder) }

    func didTapGoToArchive() { router?.selectArchiveTab() }
}
