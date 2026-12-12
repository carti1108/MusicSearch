import SharedArchiveDomain
import SharedCommonDomain
import SharedSearchDomain

/// 검색 결과에서 고른 곡 또는 앨범.
enum SearchPick {
    case track(CatalogTrack)
    case album(CatalogAlbum)

    var id: CatalogID {
        switch self {
        case .track(let track): track.id
        case .album(let album): album.id
        }
    }

    var title: String {
        switch self {
        case .track(let track): track.title
        case .album(let album): album.title
        }
    }

    var artist: String {
        switch self {
        case .track(let track): track.artist
        case .album(let album): album.artist
        }
    }

    var recordKey: ArchiveRecordKey {
        switch self {
        case .track(let track): ArchiveRecordKey(track: track)
        case .album(let album): ArchiveRecordKey(album: album)
        }
    }

    /// 검색 결과 그대로에 세부장르를 넣고 나머지는 ARC-002 기본값(ARC-003-D).
    func draft(genreIDs: [String], listenDate: Timestamp) -> ArchiveItemDraft {
        var draft = ArchiveItemDraft.new(listenDate: listenDate)
        switch self {
        case .track(let track): draft.fill(from: track)
        case .album(let album): draft.fill(from: album)
        }
        draft.genreIDs = genreIDs
        return draft
    }
}

/// 검색 화면이 아카이브에 하는 일(ARC-003).
struct SearchArchiveActions {
    let fetchRecordIndex: any FetchArchiveRecordIndexUseCase
    let save: any SaveArchiveItemUseCase
    let delete: any DeleteArchiveItemUseCase
    let suggestGenres: any SuggestGenresUseCase
    let calendar: any ArchiveCalendar
}
