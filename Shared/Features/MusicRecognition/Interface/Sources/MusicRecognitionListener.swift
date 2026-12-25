import SharedArchiveDomain
import SharedSearchDomain

@MainActor
public protocol MusicRecognitionListener: AnyObject {
    /// 후보에서 곡을 골랐다. 부모가 그 곡으로 채운 새 기록 화면을 연다.
    func didSelectTrack(_ track: CatalogTrack)
    /// 고른 곡이 이미 아카이브에 있다. 부모가 그 기록의 편집 화면을 연다(ARC-003-B).
    func didSelectExistingRecord(_ item: ArchiveItem)
    func didCloseMusicRecognition()
}
