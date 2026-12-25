/// 아티스트가 낸 앨범을 찾는 포트(DIG-003-C). 이 조회를 못 하는 검색 출처가 있어 `MusicCatalog`와 나눈다.
@MainActor
public protocol ArtistAlbumCatalog: AnyObject {
    /// `artistID`를 돌려준 카탈로그에 묻는다. 다른 아티스트가 낸 발매(피처링)는 넣지 않는다. 순서는 출처가 준 그대로다.
    func albums(byArtist artistID: CatalogID) async throws(MusicCatalogError) -> [CatalogAlbum]
}
