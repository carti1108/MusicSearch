import SharedArchiveDomain
import SharedSearchDomain

@MainActor
public protocol SearchListener: AnyObject {
    func didSelectTrack(_ track: CatalogTrack)
    func didSelectAlbum(_ album: CatalogAlbum)
    func didRequestManualEntry()
    /// 음악 인식 화면을 연다(SRC-013).
    func didRequestMusicRecognition()
    /// 고르거나 하트를 누른 결과가 이미 아카이브에 있다. 부모가 그 기록의 편집 화면을 연다(ARC-003-B, D).
    func didSelectExistingRecord(_ item: ArchiveItem)
    /// 하트로 기록을 저장하거나 지웠다. 부모가 기록을 보이는 화면을 다시 불러온다.
    func didChangeArchive()
    func didCloseSearch()
}
