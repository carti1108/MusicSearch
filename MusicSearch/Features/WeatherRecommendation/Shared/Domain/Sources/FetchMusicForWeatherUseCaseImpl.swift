//
//  FetchMusicForWeatherUseCaseImpl.swift
//  MusicSearch
//
//  Created by Kiseok on 12/7/25.
//

import MSDomain

import Foundation

public protocol FetchMusicForWeatherUseCase: Sendable {
	func execute() async throws -> WeatherMusicCuration
}

public struct FetchMusicForWeatherUseCaseImpl: FetchMusicForWeatherUseCase {
	private let locationRepository: LocationRepository
	private let curationRepository: WeatherCurationRepository

	public init(
		locationRepository: LocationRepository,
		curationRepository: WeatherCurationRepository
	) {
		self.locationRepository = locationRepository
		self.curationRepository = curationRepository
	}

	public func execute() async throws -> WeatherMusicCuration {
		let location = try await self.locationRepository.fetchCurrentLocation()
		return try await self.curationRepository.fetchCuration(
			latitude: location.latitude,
			longitude: location.longitude
		)
	}
}
