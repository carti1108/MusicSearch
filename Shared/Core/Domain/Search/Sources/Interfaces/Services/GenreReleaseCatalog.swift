/// 세부장르 이름으로 발매와 곡을 찾는 포트(MAP-002).
/// 이 조회를 못 하는 검색 출처가 있고, 넘겨 볼 만큼 받아야 해서 `MusicCatalog`와 나눈다.
@MainActor
public protocol GenreReleaseCatalog: AnyObject {
    /// 이름이 장르와 맞는 발매. 순서는 출처가 준 그대로다.
    func albums(matchingGenre genreName: String) async throws(MusicCatalogError) -> [CatalogAlbum]
    /// 이름이 장르와 맞는 곡.
    func tracks(matchingGenre genreName: String) async throws(MusicCatalogError) -> [CatalogTrack]
}
