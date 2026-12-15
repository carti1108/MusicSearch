import SharedCommonDomain
import SharedSearchDomain

/// 백엔드를 거친 Spotify 검색으로 구현한 `MusicCatalog`(ADR-0025, ARC-010). 공개 배포 전까지만 쓴다(#98).
///
/// Spotify 결과에는 미리듣기 주소가 없어 `previewURL`은 늘 nil이다. 미리듣기는 따로 찾는다(COM-009-H).
@MainActor
public final class BackendMusicCatalog: MusicCatalog {
    public nonisolated static let provider = "spotify"

    private let remote: any SearchRemoteDataSource
    private let market: String

    /// - Parameter deviceRegion: 기기 지역의 ISO 국가 코드. 대소문자는 가리지 않는다.
    public init(remote: any SearchRemoteDataSource, deviceRegion: String) {
        self.remote = remote
        self.market = deviceRegion.uppercased()
    }

    public func searchTracks(matching query: String) async throws(MusicCatalogError) -> [CatalogTrack] {
        let body: TrackSearchBody
        do {
            body = try await remote.searchTracks(query: query, market: market)
        } catch {
            throw Self.catalogError(error)
        }
        return body.tracks.map { track in
            CatalogTrack(
                id: Self.id(track.id),
                title: track.title,
                artist: track.artist,
                albumID: track.albumId.map(Self.id),
                albumTitle: track.albumTitle,
                artworkURL: track.artworkUrl,
                releaseDate: track.releaseDate.flatMap(Self.releaseDate)
            )
        }
    }

    public func searchAlbums(matching query: String) async throws(MusicCatalogError) -> [CatalogAlbum] {
        let body: AlbumSearchBody
        do {
            body = try await remote.searchAlbums(query: query, market: market)
        } catch {
            throw Self.catalogError(error)
        }
        return body.albums.map { album in
            CatalogAlbum(
                id: Self.id(album.id),
                title: album.title,
                artist: album.artist,
                artworkURL: album.artworkUrl,
                releaseDate: album.releaseDate.flatMap(Self.releaseDate),
                trackCount: album.trackCount
            )
        }
    }

    /// 수록곡 응답에는 앨범 정보가 없어 고른 앨범의 제목·커버·발매일을 채운다.
    public func tracks(in album: CatalogAlbum) async throws(MusicCatalogError) -> [CatalogTrack] {
        let body: AlbumTracksBody
        do {
            body = try await remote.albumTracks(albumID: album.id.value, market: market)
        } catch {
            throw Self.catalogError(error)
        }
        return body.tracks.map { track in
            CatalogTrack(
                id: Self.id(track.id),
                title: track.title,
                artist: track.artist,
                albumID: album.id,
                albumTitle: album.title,
                artworkURL: album.artworkURL,
                releaseDate: album.releaseDate
            )
        }
    }

    private static func id(_ value: String) -> CatalogID {
        CatalogID(provider: provider, value: value)
    }

    /// Spotify 발매일 정밀도는 연·연월·연월일 중 하나다. 빠진 달·일은 1로 채운다.
    static func releaseDate(_ text: String) -> CivilDate? {
        switch text.count {
        case 4: CivilDate(isoDate: text + "-01-01")
        case 7: CivilDate(isoDate: text + "-01")
        default: CivilDate(isoDate: text)
        }
    }

    private static func catalogError(_ error: BackendError) -> MusicCatalogError {
        switch error {
        case .cancelled: .cancelled
        case .malformedResponse: .malformedResponse
        default: .unavailable
        }
    }
}
