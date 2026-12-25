/// 곡·앨범 검색 출처의 포트(ARC-010). 피처는 이 프로토콜만 안다.
/// 구현은 백엔드를 거친 Spotify(`BackendMusicCatalog`, ADR-0025)와 iTunes(`ITunesMusicCatalog`, ADR-0018) 둘이고, 조립 모듈이 용도에 맞게 고른다.
@MainActor
public protocol MusicCatalog: AnyObject {
    func searchTracks(matching query: String) async throws(MusicCatalogError) -> [CatalogTrack]
    func searchAlbums(matching query: String) async throws(MusicCatalogError) -> [CatalogAlbum]
    /// 앨범 수록곡. 그 앨범을 돌려준 카탈로그에 묻는다.
    func tracks(in album: CatalogAlbum) async throws(MusicCatalogError) -> [CatalogTrack]
}
