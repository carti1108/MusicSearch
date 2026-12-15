/// 백엔드 곡 검색 응답(`GET /api/v1/search/tracks`, ARC-010, ADR-0025).
public struct TrackSearchBody: Decodable, Sendable {
    public struct Track: Decodable, Sendable {
        public let id: String
        public let title: String
        public let artist: String
        public let albumId: String?
        public let albumTitle: String?
        public let artworkUrl: String?
        /// Spotify가 준 그대로: `yyyy`, `yyyy-MM`, `yyyy-MM-dd`
        public let releaseDate: String?

        public init(
            id: String, title: String, artist: String, albumId: String?, albumTitle: String?,
            artworkUrl: String?, releaseDate: String?
        ) {
            self.id = id
            self.title = title
            self.artist = artist
            self.albumId = albumId
            self.albumTitle = albumTitle
            self.artworkUrl = artworkUrl
            self.releaseDate = releaseDate
        }
    }

    public let tracks: [Track]

    public init(tracks: [Track]) {
        self.tracks = tracks
    }
}

/// 백엔드 앨범 검색 응답(`GET /api/v1/search/albums`).
public struct AlbumSearchBody: Decodable, Sendable {
    public struct Album: Decodable, Sendable {
        public let id: String
        public let title: String
        public let artist: String
        public let artworkUrl: String?
        public let releaseDate: String?
        public let trackCount: Int?
        public let albumType: String?

        public init(
            id: String, title: String, artist: String, artworkUrl: String?, releaseDate: String?,
            trackCount: Int?, albumType: String?
        ) {
            self.id = id
            self.title = title
            self.artist = artist
            self.artworkUrl = artworkUrl
            self.releaseDate = releaseDate
            self.trackCount = trackCount
            self.albumType = albumType
        }
    }

    public let albums: [Album]

    public init(albums: [Album]) {
        self.albums = albums
    }
}

/// 백엔드 앨범 수록곡 응답(`GET /api/v1/search/albums/{id}/tracks`).
public struct AlbumTracksBody: Decodable, Sendable {
    public struct Track: Decodable, Sendable {
        public let id: String
        public let title: String
        public let artist: String

        public init(id: String, title: String, artist: String) {
            self.id = id
            self.title = title
            self.artist = artist
        }
    }

    public let tracks: [Track]

    public init(tracks: [Track]) {
        self.tracks = tracks
    }
}
