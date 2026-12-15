import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedGenreMapDomain
import SharedSearchDomain

@MainActor
public protocol ArchiveEditorDependency: Dependency {
    var saveArchiveItemUseCase: any SaveArchiveItemUseCase { get }
    var suggestGenresUseCase: any SuggestGenresUseCase { get }
    var fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase { get }
    var fetchGenreMapUseCase: any FetchGenreMapUseCase { get }
    var fetchArchiveTagsUseCase: any FetchArchiveTagsUseCase { get }
    var archiveCalendar: any ArchiveCalendar { get }
    var fetchChecklistUseCase: any FetchChecklistUseCase { get }
    /// 듣기 버튼이 열 앱(SET-002, ARC-023).
    var musicAppPreference: any MusicAppPreference { get }
    /// 수정 모드의 기록 삭제(ARC-004).
    var deleteArchiveItemUseCase: any DeleteArchiveItemUseCase { get }
}
