//
//  WeatherCurationRepositoryImpl.swift
//  MusicSearch
//

import Foundation
import NetworkLayer
import MSDomain
import MSInfrastructure
import WeatherRecommendationDomain

public struct WeatherCurationRepositoryImpl: WeatherCurationRepository {

	private let networkManager: NetworkRequesting
	private let configuration: WeatherAPIConfiguration

	public init(
		networkManager: NetworkRequesting,
		configuration: WeatherAPIConfiguration = DefaultWeatherAPIConfiguration()
	) {
		self.networkManager = networkManager
		self.configuration = configuration
	}

	public func fetchCuration(latitude: Double, longitude: Double) async throws -> WeatherMusicCuration {
		try self.validateConfiguration()
		do {
			let response: WeatherCurationResponseDTO = try await self.networkManager.perform(
				with: WeatherAPI.fetchCuration(
					lat: latitude,
					lon: longitude,
					config: self.configuration
				),
				as: WeatherCurationResponseDTO.self
			)
			return response.toDomain()
		} catch {
			throw Self.mapError(error)
		}
	}

	static func mapError(_ error: Error) -> WeatherError {
		if let error = error as? WeatherError {
			return error
		}
		if case NetworkError.httpError(_, let data) = error,
		   let data,
		   let serverError = try? JSONDecoder().decode(ServerErrorDTO.self, from: data) {
			return .server(code: serverError.code, message: serverError.message)
		}
		return .networkError(error.localizedDescription)
	}

	private func validateConfiguration() throws {
		guard let baseURL = URL(string: self.configuration.baseURL),
			  baseURL.scheme != nil,
			  baseURL.host != nil else {
			throw WeatherError.configurationError
		}
	}
}
