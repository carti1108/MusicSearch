import SharedArchiveDomain

@MainActor
public protocol GenreMapListener: AnyObject {
    /// 내 영역 시트에서 고른 기록. 부모가 그 기록의 수정 화면을 연다(MAP-001).
    func didRequestEditArchiveItem(_ item: ArchiveItem)
    /// 시트의 세부장르에서 디깅을 시작한다(MAP-002-A).
    func didRequestDigging(inGenre genreName: String)
}
