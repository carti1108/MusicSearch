//
//  WeatherCurationRepository.swift
//  MusicSearch
//

import MSDomain

import Foundation

public protocol WeatherCurationRepository: Sendable {
	func fetchCuration(latitude: Double, longitude: Double) async throws -> WeatherMusicCuration
}
