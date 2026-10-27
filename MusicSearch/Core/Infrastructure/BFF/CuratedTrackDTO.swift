//
//  CuratedTrackDTO.swift
//  MusicSearch
//
//  BFF 추천 응답(날씨·디깅)의 곡 하나 (WTR-005)
//

import Foundation
import MSDomain

public struct CuratedTrackDTO: Decodable, Sendable {
	let id: String
	let mbid: String?
	let title: String
	let artist: String
	let imageUrl: String?
	let thumbnailUrl: String?
	let albumTitle: String?
	let albumType: String?
	let releaseDate: String?
	let spotifyUrl: String?
	let link: TrackLinkDTO?

	public func toDomain() -> Track {
		Track(
			id: self.id,
			mbid: self.mbid,
			title: self.title,
			artist: self.artist,
			imageURL: self.imageUrl.flatMap { URL(string: $0) },
			thumbnailURL: self.thumbnailUrl.flatMap { URL(string: $0) },
			albumTitle: self.albumTitle,
			albumType: self.albumType,
			releaseDate: ReleaseDateParser.parse(self.releaseDate),
			spotifyUrl: self.spotifyUrl.flatMap { URL(string: $0) },
			link: self.link?.toDomain()
		)
	}
}

struct TrackLinkDTO: Decodable, Sendable {
	let url: String
	let kind: String

	/// 모르는 kind나 잘못된 url은 곡 전체를 버리지 않고 링크만 없앤다
	func toDomain() -> TrackLink? {
		guard !self.url.isEmpty, let url = URL(string: self.url) else { return nil }
		switch self.kind {
		case "track": return TrackLink(url: url, kind: .track)
		case "search": return TrackLink(url: url, kind: .search)
		default: return nil
		}
	}
}

/// BFF 실패 응답 본문 (COM-008)
public struct ServerErrorDTO: Decodable, Sendable {
	public let code: String
	public let message: String
}
