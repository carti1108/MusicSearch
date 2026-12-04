/// 곡·앨범 검색 출처의 포트(ARC-010). 피처는 이 프로토콜만 안다.
/// 지금 구현은 iTunes Search 하나다(ADR-0018). 출처를 바꾸려면 구현체만 새로 만든다.
@MainActor
public protocol MusicCatalog: AnyObject {
    func searchTracks(matching query: String) async throws(MusicCatalogError) -> [CatalogTrack]
    func searchAlbums(matching query: String) async throws(MusicCatalogError) -> [CatalogAlbum]
    /// 앨범 수록곡. 그 앨범을 돌려준 카탈로그에 묻는다.
    func tracks(in album: CatalogAlbum) async throws(MusicCatalogError) -> [CatalogTrack]
}
