import RIBs
import SharedArchiveDomain
import SharedFeatureSearchInterface
import SharedGenreMapDomain
import SharedSearchDomain

/// 자식 검색 화면의 Builder는 조립 모듈이 만들어 준다. 이 화면은 검색 화면의 Interface만 안다.
@MainActor
public protocol ArchiveEditorDependency: Dependency {
    var saveArchiveItemUseCase: any SaveArchiveItemUseCase { get }
    var suggestGenresUseCase: any SuggestGenresUseCase { get }
    var fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase { get }
    var fetchGenreMapUseCase: any FetchGenreMapUseCase { get }
    var archiveCalendar: any ArchiveCalendar { get }
    var searchBuilder: any SearchBuildable { get }
}
