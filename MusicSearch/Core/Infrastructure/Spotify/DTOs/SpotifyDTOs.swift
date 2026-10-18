//
//  SpotifyDTOs.swift
//  MusicSearch
//
//  Created by Kiseok on 2/10/26.
//

import Foundation

public struct SpotifyTokenResponse: Decodable, Sendable {
	public let access_token: String
	public let token_type: String
	public let expires_in: Int
	public let refresh_token: String?
}

public struct SpotifyUserProfileResponse: Decodable, Sendable {
    public let display_name: String?
    public let id: String
    public let images: [SpotifyImage]?
}

public struct SpotifyImage: Decodable, Sendable {
    public let url: String
    public let height: Int?
    public let width: Int?
}

public struct SpotifyTrackSearchResponse: Decodable, Sendable {
	public let tracks: SpotifyItems<SpotifyTrackDTO>
}

public struct SpotifyArtistSearchResponse: Decodable, Sendable {
	public let artists: SpotifyItems<SpotifyArtistDTO>
}

public struct SpotifyItems<T: Decodable & Sendable>: Decodable, Sendable {
	public let items: [T]
	public let total: Int?
}

public struct SpotifyArtistDTO: Decodable, Sendable {
	public let id: String?
	public let name: String
	public let uri: String?
	public let external_urls: SpotifyExternalURLs?
}

public struct SpotifyAlbumDTO: Decodable, Sendable {
	public let id: String
	public let name: String
	public let album_type: String?
	public let release_date: String?
	public let images: [SpotifyImage]?
}

public struct SpotifyTrackDTO: Decodable, Sendable {
	public let id: String
	public let name: String
	public let uri: String
	public let artists: [SpotifyArtistDTO]
	public let album: SpotifyAlbumDTO?
	public let external_urls: SpotifyExternalURLs?
}

import MSDomain

extension SpotifyTrackDTO {
	public func toDomain() -> Track {
		let artistName = self.artists.map { $0.name }.joined(separator: ", ")
		let imageString = self.album?.images?.first?.url
		let imageURL = imageString.flatMap { URL(string: $0) }
		let thumbnailString = self.album?.images?.last?.url
		let thumbnailURL = thumbnailString.flatMap { URL(string: $0) }

		let parsedReleaseDate = ReleaseDateParser.parse(self.album?.release_date)

		return Track(
			id: self.id,
			mbid: nil,
			title: self.name,
			artist: artistName,
			imageURL: imageURL,
			thumbnailURL: thumbnailURL,
			albumTitle: self.album?.name,
			albumType: self.album?.album_type,
			releaseDate: parsedReleaseDate
		)
	}
}

public struct SpotifyExternalURLs: Decodable, Sendable {
	public let spotify: String
}

public struct SpotifyPlaylistResponse: Decodable, Sendable {
    public let id: String
    public let uri: String
}

public struct SpotifySnapshotResponse: Decodable, Sendable {
    public let snapshot_id: String
}
