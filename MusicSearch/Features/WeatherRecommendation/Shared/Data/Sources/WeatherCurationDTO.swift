//
//  WeatherCurationDTO.swift
//  MusicSearch
//

import Foundation
import MSDomain
import MSInfrastructure
import WeatherRecommendationDomain

struct WeatherCurationResponseDTO: Decodable {
	let weather: WeatherSummaryDTO
	let tracks: [CuratedTrackDTO]

	func toDomain() -> WeatherMusicCuration {
		WeatherMusicCuration(
			weather: self.weather.toDomain(),
			tracks: self.tracks.map { $0.toDomain() }
		)
	}
}

struct WeatherSummaryDTO: Decodable {
	let condition: String
	let temperature: Double
	let cityName: String
	let description: String
	let iconCode: String

	func toDomain() -> Weather {
		Weather(
			temperature: self.temperature,
			condition: WeatherCondition(serverValue: self.condition),
			description: self.description,
			iconCode: self.iconCode,
			cityName: self.cityName
		)
	}
}

extension WeatherCondition {
	init(serverValue: String) {
		switch serverValue {
		case "thunderstorm": self = .thunderstorm
		case "drizzle": self = .drizzle
		case "rain": self = .rain
		case "snow": self = .snow
		case "atmosphere": self = .atmosphere
		case "clear": self = .clear
		case "clouds": self = .clouds
		default: self = .unknown
		}
	}
}
