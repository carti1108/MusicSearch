import SharedCrateDomain

@MainActor
public protocol GenreMapListener: AnyObject {
    /// 내 영역 시트의 "아카이브에서 보기". 그 세부장르로 거른 아카이브를 연다(MAP-001).
    func didRequestArchiveFilter(genreID: String)
    /// 크레이트에서 고른 곡. 부모가 세부장르를 미리 채운 기록 화면을 연다(MAP-002).
    func didRequestArchiveTrack(_ track: CrateTrack, genre: CrateGenre)
    func didRequestArchiveAlbum(_ album: CrateAlbum, genre: CrateGenre)
}
