import SharedCrateDomain

@MainActor
public protocol GenreCrateListener: AnyObject {
    /// "아카이브하기"로 고른 곡. 부모가 세부장르를 미리 채운 기록 화면을 연다(MAP-002).
    func didRequestArchiveTrack(_ track: CrateTrack, genre: CrateGenre)
    func didRequestArchiveAlbum(_ album: CrateAlbum, genre: CrateGenre)
    func didCloseGenreCrate()
}
