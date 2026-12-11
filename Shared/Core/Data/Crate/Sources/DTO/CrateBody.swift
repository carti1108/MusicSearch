import SharedCrateDomain
import SharedCommonDomain

/// 응답의 `albums`는 앱에서 쓰지 않아 읽지 않는다(MAP-002).
public struct CrateBody: Decodable, Sendable {
    public struct Genre: Decodable, Sendable {
        public let id: String
        public let displayName: String
    }

    public struct Link: Decodable, Sendable {
        public let url: String
        public let kind: String
    }

    public struct Track: Decodable, Sendable {
        public let id: String
        public let title: String
        public let artist: String
        public let imageUrl: String?
        public let thumbnailUrl: String?
        public let albumTitle: String?
        public let albumType: String?
        public let releaseDate: String?
        public let link: Link?

        var domain: CrateTrack {
            CrateTrack(
                id: id, title: title, artist: artist, imageURL: imageUrl, thumbnailURL: thumbnailUrl,
                albumTitle: albumTitle, albumType: albumType, releaseDate: releaseDate,
                // 모르는 kind의 링크는 버린다.
                link: link.flatMap { link in TrackLink.Kind(rawValue: link.kind).map { TrackLink(url: link.url, kind: $0) } }
            )
        }
    }

    public let genre: Genre
    public let tracks: [Track]

    var domain: GenreCrate {
        GenreCrate(
            genre: CrateGenre(id: genre.id, displayName: genre.displayName),
            tracks: tracks.map(\.domain)
        )
    }
}
