import SharedArchiveDomain
import SharedCrateDomain

@MainActor
public protocol GenreMapListener: AnyObject {
    /// 내 영역 시트에서 고른 기록. 부모가 그 기록의 수정 화면을 연다(MAP-001).
    func didRequestEditArchiveItem(_ item: ArchiveItem)
    /// 크레이트에서 하트로 기록을 저장하거나 지웠다. 부모가 기록을 보이는 화면을 다시 불러온다(MAP-002).
    func didChangeArchive()
}
