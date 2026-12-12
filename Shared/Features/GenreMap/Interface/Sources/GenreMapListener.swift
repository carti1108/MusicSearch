import SharedArchiveDomain

@MainActor
public protocol GenreMapListener: AnyObject {
    /// 내 영역 시트에서 고른 기록. 부모가 그 기록의 수정 화면을 연다(MAP-001).
    func didRequestEditArchiveItem(_ item: ArchiveItem)
}
