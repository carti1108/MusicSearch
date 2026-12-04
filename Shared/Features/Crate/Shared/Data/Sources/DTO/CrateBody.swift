import SharedCrateDomain
import SharedDomain

struct CrateBody: Decodable {
    struct Genre: Decodable {
        let id: String
        let displayName: String
    }

    struct Album: Decodable {
        let id: String
        let title: String
        let artist: String
        let imageUrl: String?
    }

    struct Link: Decodable {
        let url: String
        let kind: String
    }

    struct Track: Decodable {
        let id: String
        let title: String
        let artist: String
        let imageUrl: String?
        let thumbnailUrl: String?
        let albumTitle: String?
        let albumType: String?
        let releaseDate: String?
        let link: Link?

        var domain: CrateTrack {
            CrateTrack(
                id: id, title: title, artist: artist, imageURL: imageUrl, thumbnailURL: thumbnailUrl,
                albumTitle: albumTitle, albumType: albumType, releaseDate: releaseDate,
                // 모르는 kind의 링크는 버린다.
                link: link.flatMap { link in TrackLink.Kind(rawValue: link.kind).map { TrackLink(url: link.url, kind: $0) } }
            )
        }
    }

    let genre: Genre
    let albums: [Album]
    let tracks: [Track]

    var domain: GenreCrate {
        GenreCrate(
            genre: CrateGenre(id: genre.id, displayName: genre.displayName),
            albums: albums.map { CrateAlbum(id: $0.id, title: $0.title, artist: $0.artist, imageURL: $0.imageUrl) },
            tracks: tracks.map(\.domain)
        )
    }
}
