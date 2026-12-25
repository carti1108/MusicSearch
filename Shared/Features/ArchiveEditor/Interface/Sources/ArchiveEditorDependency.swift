import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedGenreMapDomain
import SharedSearchDomain

@MainActor
public protocol ArchiveEditorDependency: Dependency {
    var saveArchiveItemUseCase: any SaveArchiveItemUseCase { get }
    /// 크레이트에서 연 기록을 저장한다(DIG-004-F).
    var recordCrateItemUseCase: any RecordCrateItemUseCase { get }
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
    /// 30초 미리듣기 주소 찾기와 재생기(COM-009).
    var findPreviewURLUseCase: any FindPreviewURLUseCase { get }
    var audioPreviewPlayer: any AudioPreviewPlayer { get }
}
