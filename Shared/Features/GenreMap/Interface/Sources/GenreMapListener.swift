import SharedArchiveDomain
import SharedCrateDomain

@MainActor
public protocol GenreMapListener: AnyObject {
    /// 내 영역 시트에서 고른 기록. 부모가 그 기록의 수정 화면을 연다(MAP-001).
    func didRequestEditArchiveItem(_ item: ArchiveItem)
    /// 크레이트에서 고른 곡. 부모가 세부장르를 미리 채운 기록 화면을 연다(MAP-002).
    func didRequestArchiveTrack(_ track: CrateTrack, genre: CrateGenre)
    func didRequestArchiveAlbum(_ album: CrateAlbum, genre: CrateGenre)
}
