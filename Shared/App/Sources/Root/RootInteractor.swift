import RIBs
import SharedArchiveDomain
import SharedCrateDomain
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveInterface
import SharedFeatureGenreMapInterface

@MainActor
protocol RootRouting: AnyObject {
    func attachTabs()
    func routeToFolders()
    func routeAwayFromFolders()
    func routeToFolderDetail(_ folder: FolderItem)
    func routeAwayFromTopFolderDetail()
    func routeToEditor(_ start: ArchiveEditorStart)
    func routeAwayFromEditor()
    func showArchive(filteredBy genreID: String)
    func refreshAfterSave()
}

/// 자식 화면의 요청을 화면 이동으로 바꾼다(ARC-004, ARC-007, MAP-001, MAP-002).
final class RootInteractor: Interactor,
    ArchiveListener, ArchiveFolderListener, ArchiveFolderDetailListener, ArchiveEditorListener, GenreMapListener
{
    weak var router: (any RootRouting)?

    override func didBecomeActive() {
        router?.attachTabs()
    }

    // MARK: - 아카이브 메인

    func didTapAdd() { router?.routeToEditor(.new) }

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

    // MARK: - 기록 화면

    func didSaveArchiveItem(_ item: ArchiveItem) {
        router?.routeAwayFromEditor()
        router?.refreshAfterSave()
    }

    func didCloseArchiveEditor() { router?.routeAwayFromEditor() }

    // MARK: - 장르 맵

    func didRequestArchiveFilter(genreID: String) { router?.showArchive(filteredBy: genreID) }

    func didRequestArchiveTrack(_ track: CrateTrack, genre: CrateGenre) {
        router?.routeToEditor(.prefilled(ArchiveEditorPrefill(track: track, genre: genre)))
    }

    func didRequestArchiveAlbum(_ album: CrateAlbum, genre: CrateGenre) {
        router?.routeToEditor(.prefilled(ArchiveEditorPrefill(album: album, genre: genre)))
    }
}
