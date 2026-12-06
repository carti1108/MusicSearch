/// 앨범 수록곡을 가져온다. 아카이브할 때 하이라이트 곡 후보로 쓴다(ARC-019).
@MainActor
public protocol FetchAlbumTracksUseCase: AnyObject {
    func execute(album: CatalogAlbum) async throws(MusicCatalogError) -> [CatalogTrack]
}
