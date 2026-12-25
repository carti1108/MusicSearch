import SharedCommonDomain
import SharedSearchDomain

public struct ITunesResult: Decodable, Sendable {
    public let wrapperType: String?
    public let kind: String?
    public let artistId: Int64?
    public let trackId: Int64?
    public let collectionId: Int64?
    public let trackName: String?
    public let collectionName: String?
    public let artistName: String?
    public let artworkUrl100: String?
    public let previewUrl: String?
    public let releaseDate: String?
    public let primaryGenreName: String?
    public let trackCount: Int?

    /// 곡이 아니거나 필수 값이 없으면 nil.
    var track: CatalogTrack? {
        guard wrapperType == "track", kind == "song", let trackId, let trackName, let artistName else { return nil }
        return CatalogTrack(
            id: Self.id(trackId),
            title: trackName,
            artist: artistName,
            artistID: artistId.map(Self.id),
            albumID: collectionId.map(Self.id),
            albumTitle: collectionName,
            artworkURL: ArtworkURL.highResolution(artworkUrl100),
            previewURL: previewUrl,
            releaseDate: releaseDate.flatMap(CivilDate.init(isoDate:)),
            genreName: primaryGenreName
        )
    }

    /// 앨범이 아니거나 필수 값이 없으면 nil.
    var album: CatalogAlbum? {
        guard wrapperType == "collection", let collectionId, let collectionName, let artistName else { return nil }
        return CatalogAlbum(
            id: Self.id(collectionId),
            title: collectionName,
            artist: artistName,
            artistID: artistId.map(Self.id),
            artworkURL: ArtworkURL.highResolution(artworkUrl100),
            releaseDate: releaseDate.flatMap(CivilDate.init(isoDate:)),
            genreName: primaryGenreName,
            trackCount: trackCount
        )
    }

    private static func id(_ value: Int64) -> CatalogID {
        CatalogID(provider: ITunesMusicCatalog.provider, value: "\(value)")
    }
}
