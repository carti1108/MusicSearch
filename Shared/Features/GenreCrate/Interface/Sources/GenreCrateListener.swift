import SharedArchiveDomain

@MainActor
public protocol GenreCrateListener: AnyObject {
    /// 하트로 기록을 저장하거나 지웠다. 부모가 기록을 보이는 화면을 다시 불러온다(MAP-002, 내 영역 전환).
    func didChangeArchive()
    func didCloseGenreCrate()
    /// 이미 아카이브에 있는 곡의 하트를 눌렀다. 부모가 그 기록의 편집 화면을 연다(ARC-003-D).
    func didRequestOpenArchiveItem(_ item: ArchiveItem)
}
