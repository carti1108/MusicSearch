//
//  WeatherTagMapper.swift
//  MusicSearch
//
//  Created by Kiseok on 12/7/25.
//

import MSDomain

import Foundation

public struct WeatherTagMapper: Sendable {

	public init() {}

	public func map(condition: WeatherCondition) -> String {
		candidates(for: condition).randomElement() ?? "pop"
	}

	/// 날씨별 무드 태그 후보 풀 (WTR-004)
	func candidates(for condition: WeatherCondition) -> [String] {
		switch condition {
		case .thunderstorm:
			return ["rock", "metal", "dark ambient", "storm"]

		case .rain, .drizzle:
			return ["jazz", "blues", "lofi", "piano", "sad"]

		case .snow:
			return ["acoustic", "classical", "warm", "winter"]

		case .atmosphere:
			return ["dream pop", "shoegaze", "ambient", "electronic"]

		case .clear:
			return ["pop", "dance", "summer", "happy", "driving"]

		case .clouds:
			return ["indie", "chill", "acoustic", "r-n-b"]

		case .unknown:
			return ["pop"]
		}
	}
}
