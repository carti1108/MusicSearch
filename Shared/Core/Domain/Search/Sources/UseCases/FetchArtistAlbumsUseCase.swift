/// 같은 아티스트의 다른 앨범을 가져온다(DIG-003-C).
@MainActor
public protocol FetchArtistAlbumsUseCase: AnyObject {
    /// `releaseID`(출발점이 된 발매)는 뺀다. 순서는 출처가 준 그대로이고, 무작위로 섞는 일(DIG-003-D)은 화면이 한다.
    func execute(artistID: CatalogID, excluding releaseID: CatalogID) async throws(MusicCatalogError) -> [CatalogAlbum]
}
