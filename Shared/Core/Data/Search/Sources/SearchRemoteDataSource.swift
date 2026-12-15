import SharedCommonDomain

/// 백엔드 곡·앨범 검색 API(ARC-010, ADR-0025). 구현은 Infrastructure가 한다.
@MainActor
public protocol SearchRemoteDataSource: AnyObject {
    func searchTracks(query: String, market: String) async throws(BackendError) -> TrackSearchBody
    func searchAlbums(query: String, market: String) async throws(BackendError) -> AlbumSearchBody
    func albumTracks(albumID: String, market: String) async throws(BackendError) -> AlbumTracksBody
}
