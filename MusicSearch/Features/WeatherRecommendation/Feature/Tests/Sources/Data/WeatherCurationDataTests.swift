//
//  WeatherCurationDataTests.swift
//  MusicSearchTests
//

import MSDomain

import Foundation
import NetworkLayer
import Testing
import WeatherRecommendationDomain
@testable import WeatherRecommendationData

struct WeatherCurationDataTests {

	private let successJSON = """
	{
	  "weather": { "condition": "rain", "temperature": 12.34, "cityName": "Seoul", "description": "light rain", "iconCode": "10d" },
	  "tracks": [
	    {
	      "id": "a1", "mbid": null, "title": "Song", "artist": "Artist",
	      "imageUrl": "https://example.com/i.jpg", "thumbnailUrl": null,
	      "albumTitle": "Album", "albumType": "single",
	      "releaseDate": "2021-05", "spotifyUrl": "https://open.spotify.com/track/abc",
	      "link": { "url": "https://open.spotify.com/track/abc", "kind": "track" }
	    },
	    {
	      "id": "a2", "mbid": null, "title": "Bare", "artist": "Artist",
	      "imageUrl": null, "thumbnailUrl": null, "albumTitle": null,
	      "albumType": null, "releaseDate": null, "spotifyUrl": null,
	      "link": { "url": "https://open.spotify.com/search/Bare%20Artist", "kind": "search" }
	    }
	  ]
	}
	""".data(using: .utf8)!

	@Test("BFF 성공 응답을 날씨와 곡 도메인으로 변환하는가")
	func decodesSuccessResponse() throws {
		// When
		let dto = try JSONDecoder().decode(WeatherCurationResponseDTO.self, from: self.successJSON)
		let curation = dto.toDomain()

		// Then
		#expect(curation.weather.condition == .rain)
		#expect(curation.weather.temperature == 12.34)
		#expect(curation.weather.cityName == "Seoul")
		#expect(curation.tracks.count == 2)
		#expect(curation.tracks[0].spotifyUrl?.absoluteString == "https://open.spotify.com/track/abc")
		#expect(curation.tracks[0].releaseDate != nil)
		#expect(curation.tracks[0].thumbnailURL == nil)
		#expect(curation.tracks[0].link == TrackLink(url: URL(string: "https://open.spotify.com/track/abc")!, kind: .track))
		#expect(curation.tracks[1].link == TrackLink(url: URL(string: "https://open.spotify.com/search/Bare%20Artist")!, kind: .search))
	}

	@Test("null 필드는 옵셔널로 디코딩되는가")
	func decodesNullFieldsAsNil() throws {
		// When
		let dto = try JSONDecoder().decode(WeatherCurationResponseDTO.self, from: self.successJSON)
		let bare = dto.toDomain().tracks[1]

		// Then
		#expect(bare.imageURL == nil)
		#expect(bare.albumTitle == nil)
		#expect(bare.releaseDate == nil)
		#expect(bare.spotifyUrl == nil)
	}

	@Test("condition 문자열 8종과 알 수 없는 값이 WeatherCondition으로 매핑되는가", arguments: [
		("thunderstorm", WeatherCondition.thunderstorm),
		("drizzle", .drizzle),
		("rain", .rain),
		("snow", .snow),
		("atmosphere", .atmosphere),
		("clear", .clear),
		("clouds", .clouds),
		("tornado", .unknown)
	])
	func mapsCondition(raw: String, expected: WeatherCondition) {
		#expect(WeatherCondition(serverValue: raw) == expected)
	}

	@Test("서버 에러 본문 {code, message}가 WeatherError.server로 변환되는가")
	func mapsServerErrorBody() {
		// Given
		let body = #"{"code":"WEATHER_UNAVAILABLE","message":"날씨 정보를 불러오지 못했습니다."}"#.data(using: .utf8)

		// When
		let error = WeatherCurationRepositoryImpl.mapError(NetworkError.httpError(statusCode: 502, data: body))

		// Then
		#expect(error == .server(code: "WEATHER_UNAVAILABLE", message: "날씨 정보를 불러오지 못했습니다."))
		#expect(error.errorDescription == "날씨 정보를 불러오지 못했습니다.")
	}

	@Test("요청이 잘못된 400·404 계열은 재시도 불가, 502·500 계열과 기타 에러는 재시도 가능한가", arguments: [
		("INVALID_REQUEST", false),
		("INVALID_COORDINATE", false),
		("NOT_FOUND", false),
		("WEATHER_UNAVAILABLE", true),
		("TRACKS_UNAVAILABLE", true),
		("INTERNAL_ERROR", true)
	])
	func isRetryableByServerCode(code: String, expected: Bool) {
		#expect(WeatherError.server(code: code, message: "m").isRetryable == expected)
		#expect(WeatherError.locationFetchFailed.isRetryable)
		#expect(WeatherError.networkError("x").isRetryable)
	}

	@Test("본문을 해석할 수 없는 HTTP 에러는 networkError로 변환되는가")
	func mapsUndecodableHttpErrorToNetworkError() {
		// When
		let error = WeatherCurationRepositoryImpl.mapError(NetworkError.httpError(statusCode: 500, data: nil))

		// Then
		guard case .networkError = error else {
			Issue.record("networkError가 아닙니다: \(error)")
			return
		}
	}
}
