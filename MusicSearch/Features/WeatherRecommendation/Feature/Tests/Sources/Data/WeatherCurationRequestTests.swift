//
//  WeatherCurationRequestTests.swift
//  MusicSearchTests
//

import MSDomain
import MSTesting

import Foundation
import NetworkLayer
import Testing
@testable import WeatherRecommendationData

struct WeatherCurationRequestTests {

	private struct StubConfiguration: WeatherAPIConfiguration {
		let baseURL = "http://localhost:8080"
		let apiPath = "/api/v1/curation/weather"
	}

	private func sentParameters(app: MusicApp) async throws -> [String: Any] {
		// Given
		let network = MockNetworkManager(errorToThrow: URLError(.notConnectedToInternet))
		let sut = WeatherCurationRepositoryImpl(
			networkManager: network,
			configuration: StubConfiguration(),
			musicAppPreferenceRepository: MockMusicAppPreferenceRepository(currentApp: app)
		)

		// When
		_ = try? await sut.fetchCuration(latitude: 37.5, longitude: 127.0)

		// Then
		let endpoint = try #require(network.lastEndpoint)
		guard case .requestParameters(let parameters, _) = endpoint.task else {
			Issue.record("쿼리 파라미터 요청이 아닙니다")
			return [:]
		}
		return parameters
	}

	@Test("고른 음악 앱을 app 파라미터로 보낸다 (SET-002)", arguments: [
		(MusicApp.spotify, "spotify"),
		(MusicApp.appleMusic, "apple-music")
	])
	func sendsSelectedApp(app: MusicApp, expected: String) async throws {
		let parameters = try await self.sentParameters(app: app)

		#expect(parameters["app"] as? String == expected)
		#expect(parameters["lat"] as? Double == 37.5)
		#expect(parameters["lon"] as? Double == 127.0)
	}
}
