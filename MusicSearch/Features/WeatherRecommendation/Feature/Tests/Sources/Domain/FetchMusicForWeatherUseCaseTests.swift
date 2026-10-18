//
//  FetchMusicForWeatherUseCaseTests.swift
//  MusicSearchTests
//

import MSDomain

import Foundation
import Testing
import WeatherRecommendationDomain

struct FetchMusicForWeatherUseCaseTests {

	private struct StubLocationRepository: LocationRepository {
		let result: Result<(latitude: Double, longitude: Double), WeatherError>

		func fetchCurrentLocation() async throws -> (latitude: Double, longitude: Double) {
			try self.result.get()
		}
	}

	private final class SpyCurationRepository: WeatherCurationRepository, @unchecked Sendable {
		private(set) var receivedCoordinates: [(Double, Double)] = []
		let curation = WeatherMusicCuration(
			weather: Weather(temperature: 20, condition: .clear, description: "", iconCode: "", cityName: "Seoul"),
			tracks: [Track(title: "T", artist: "A", imageURL: nil)]
		)

		func fetchCuration(latitude: Double, longitude: Double) async throws -> WeatherMusicCuration {
			self.receivedCoordinates.append((latitude, longitude))
			return self.curation
		}
	}

	@Test("현재 위치의 위경도로 BFF 큐레이션을 한 번 요청하는가")
	func requestsCurationWithCurrentLocation() async throws {
		// Given
		let curationRepository = SpyCurationRepository()
		let useCase = FetchMusicForWeatherUseCaseImpl(
			locationRepository: StubLocationRepository(result: .success((37.5665, 126.978))),
			curationRepository: curationRepository
		)

		// When
		let result = try await useCase.execute()

		// Then
		#expect(curationRepository.receivedCoordinates.count == 1)
		#expect(curationRepository.receivedCoordinates.first?.0 == 37.5665)
		#expect(curationRepository.receivedCoordinates.first?.1 == 126.978)
		#expect(result.tracks.count == 1)
	}

	@Test("위치를 얻지 못하면 BFF를 호출하지 않고 에러를 전달하는가")
	func doesNotCallBFFWhenLocationFails() async {
		// Given
		let curationRepository = SpyCurationRepository()
		let useCase = FetchMusicForWeatherUseCaseImpl(
			locationRepository: StubLocationRepository(result: .failure(.locationPermissionDenied)),
			curationRepository: curationRepository
		)

		// When / Then
		await #expect(throws: WeatherError.locationPermissionDenied) {
			try await useCase.execute()
		}
		#expect(curationRepository.receivedCoordinates.isEmpty)
	}
}
