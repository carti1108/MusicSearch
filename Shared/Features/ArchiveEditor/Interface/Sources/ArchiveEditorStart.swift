import SharedArchiveDomain
import SharedSearchDomain

/// 기록 화면을 여는 방식.
public enum ArchiveEditorStart: Equatable, Sendable {
    /// 빈 새 기록(ARC-002 기본값).
    case new
    /// 저장된 항목 수정(ARC-004).
    case edit(ArchiveItem)
    /// 크레이트에서 고른 작품으로 채운 새 기록(MAP-002).
    case prefilled(ArchiveEditorPrefill)
    /// 검색에서 고른 곡. 열면서 세부장르를 제안받는다.
    case searchedTrack(CatalogTrack)
    /// 검색에서 고른 앨범. 열면서 세부장르를 제안받고 수록곡을 하이라이트 후보로 불러온다(ARC-019).
    case searchedAlbum(CatalogAlbum)
    /// 크레이트에서 고른 곡(DIG-004-F). 저장하면 크레이트에서 빠진다. 열면서 세부장르를 제안받는다.
    case crateItem(CrateItem)
}

/// 새 기록에 미리 채울 값. 세부장르 하나와 고른 작품의 정보다.
public struct ArchiveEditorPrefill: Equatable, Sendable {
    public let kind: ArchiveKind
    public let title: String
    public let artist: String
    public let albumTitle: String?
    public let artworkURL: String?
    public let genreID: String

    public init(kind: ArchiveKind, title: String, artist: String, albumTitle: String?, artworkURL: String?, genreID: String) {
        self.kind = kind
        self.title = title
        self.artist = artist
        self.albumTitle = albumTitle
        self.artworkURL = artworkURL
        self.genreID = genreID
    }
}
