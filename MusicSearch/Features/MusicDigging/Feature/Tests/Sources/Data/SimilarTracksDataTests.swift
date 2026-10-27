//
//  SimilarTracksDataTests.swift
//  MusicSearchTests
//

import MSDomain
import MSTesting

import Foundation
import NetworkLayer
import Testing
import MusicDiggingDomain
@testable import MusicDiggingData

struct SimilarTracksDataTests {

	private struct StubConfiguration: SimilarTracksAPIConfiguration {
		var baseURL = "http://localhost:8080"
		let apiPath = "/api/v1/curation/similar"
	}

	private let seed = Track(title: "밤편지", artist: "아이유", imageURL: nil)

	private let successJSON = Data("""
	{
	  "seed": { "title": "밤편지", "artist": "아이유" },
	  "tracks": [
	    {
	      "id": "key:through the night|iu", "mbid": null, "title": "Through the Night", "artist": "IU",
	      "imageUrl": "https://example.com/i.jpg", "thumbnailUrl": null,
	      "albumTitle": "Palette", "albumType": "album", "releaseDate": "2017-04-21",
	      "spotifyUrl": null,
	      "link": { "url": "https://music.apple.com/search?term=Through%20the%20Night%20IU", "kind": "search" }
	    }
	  ]
	}
	""".utf8)

	private func makeSUT(
		network: MockNetworkManager,
		app: MusicApp = .spotify,
		configuration: StubConfiguration = StubConfiguration()
	) -> SimilarTracksRepositoryImpl {
		SimilarTracksRepositoryImpl(
			networkManager: network,
			configuration: configuration,
			musicAppPreferenceRepository: MockMusicAppPreferenceRepository(currentApp: app)
		)
	}

	@Test("시드 곡명·가수와 고른 음악 앱을 서버에 보낸다 (DIG-001, SET-002)")
	func sendsSeedAndApp() async throws {
		// Given
		let network = MockNetworkManager(errorToThrow: URLError(.notConnectedToInternet))
		let sut = self.makeSUT(network: network, app: .appleMusic)

		// When
		_ = try? await sut.fetchSimilarTracks(to: self.seed)

		// Then
		let endpoint = try #require(network.lastEndpoint)
		#expect(endpoint.path == "/api/v1/curation/similar")
		guard case .requestParameters(let parameters, _) = endpoint.task else {
			Issue.record("쿼리 파라미터 요청이 아닙니다")
			return
		}
		#expect(parameters["title"] as? String == "밤편지")
		#expect(parameters["artist"] as? String == "아이유")
		#expect(parameters["app"] as? String == "apple-music")
	}

	@Test("서버 응답의 곡을 링크까지 도메인 곡으로 바꾼다")
	func mapsResponseTracks() async throws {
		// Given
		let dto = try JSONDecoder().decode(SimilarTracksResponseDTO.self, from: self.successJSON)
		let sut = self.makeSUT(network: MockNetworkManager(responseToReturn: dto))

		// When
		let tracks = try await sut.fetchSimilarTracks(to: self.seed)

		// Then
		#expect(tracks.map(\.title) == ["Through the Night"])
		#expect(tracks[0].imageURL?.absoluteString == "https://example.com/i.jpg")
		#expect(tracks[0].link?.kind == .search)
	}

	@Test("서버 에러 본문 {code, message}를 server 에러로 바꾼다 (COM-008)")
	func mapsServerErrorBody() async {
		// Given
		let body = Data(#"{"code":"TRACKS_UNAVAILABLE","message":"추천 곡을 불러오지 못했습니다."}"#.utf8)
		let network = MockNetworkManager(errorToThrow: NetworkError.httpError(statusCode: 502, data: body))
		let sut = self.makeSUT(network: network)

		// When, Then
		await #expect(throws: SimilarTracksError.server(code: "TRACKS_UNAVAILABLE", message: "추천 곡을 불러오지 못했습니다.")) {
			try await sut.fetchSimilarTracks(to: self.seed)
		}
	}

	@Test("서버 주소 설정이 없으면 요청하지 않고 configurationError다")
	func failsWithoutBaseURL() async {
		// Given
		let network = MockNetworkManager()
		let sut = self.makeSUT(network: network, configuration: StubConfiguration(baseURL: ""))

		// When, Then
		await #expect(throws: SimilarTracksError.configurationError) {
			try await sut.fetchSimilarTracks(to: self.seed)
		}
		#expect(network.requestCount == 0)
	}
}
