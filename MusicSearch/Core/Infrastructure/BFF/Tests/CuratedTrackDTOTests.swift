import Testing
import Foundation
import MSDomain
@testable import MSInfrastructure

struct CuratedTrackDTOTests {

	private func decode(_ json: String) throws -> CuratedTrackDTO {
		try JSONDecoder().decode(CuratedTrackDTO.self, from: Data(json.utf8))
	}

	private func trackJSON(link: String) -> String {
		"""
		{
		  "id": "a1", "mbid": null, "title": "Song", "artist": "Artist",
		  "imageUrl": null, "thumbnailUrl": null, "albumTitle": null,
		  "albumType": null, "releaseDate": null, "spotifyUrl": null\(link)
		}
		"""
	}

	@Test("link의 kind track·search를 도메인 링크로 바꾼다", arguments: [
		("track", TrackLink.Kind.track),
		("search", .search)
	])
	func mapsLink(raw: String, expected: TrackLink.Kind) throws {
		// When
		let track = try self.decode(self.trackJSON(
			link: #", "link": { "url": "https://open.spotify.com/track/abc", "kind": "\#(raw)" }"#
		)).toDomain()

		// Then
		#expect(track.link == TrackLink(url: URL(string: "https://open.spotify.com/track/abc")!, kind: expected))
	}

	@Test("link가 없거나 null이면 링크 없음이다", arguments: ["", #", "link": null"#])
	func missingLinkIsNil(link: String) throws {
		#expect(try self.decode(self.trackJSON(link: link)).toDomain().link == nil)
	}

	@Test("모르는 kind나 빈 url은 응답 전체를 깨지 않고 링크 없음으로 둔다", arguments: [
		#", "link": { "url": "https://open.spotify.com/track/abc", "kind": "album" }"#,
		#", "link": { "url": "", "kind": "track" }"#
	])
	func invalidLinkIsNil(link: String) throws {
		#expect(try self.decode(self.trackJSON(link: link)).toDomain().link == nil)
	}
}
