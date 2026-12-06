import SharedArchiveDomain

/// 기록 화면을 여는 방식.
public enum ArchiveEditorStart: Equatable, Sendable {
    /// 빈 새 기록(ARC-002 기본값).
    case new
    /// 저장된 항목 수정(ARC-004).
    case edit(ArchiveItem)
    /// 크레이트에서 고른 작품으로 채운 새 기록(MAP-002).
    case prefilled(ArchiveEditorPrefill)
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
