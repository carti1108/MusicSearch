//
//  WeatherDesignMappingTests.swift
//  MusicSearchTests
//

import Testing
import MSDesignSystem
import WeatherRecommendationDomain
@testable import FeatureWeatherRecommendation

@Suite struct WeatherDesignMappingTests {
	/// WTR-008: 상태별 그라데이션, unknown은 기본 배경.
	@Test(arguments: [
		(WeatherCondition.clear, DSBackdropSource.weather(.clear)),
		(.clouds, .weather(.clouds)),
		(.atmosphere, .weather(.clouds)),
		(.rain, .weather(.rain)),
		(.drizzle, .weather(.rain)),
		(.thunderstorm, .weather(.thunderstorm)),
		(.snow, .weather(.snow)),
		(.unknown, .dark),
	])
	func mapsEveryCondition(_ condition: WeatherCondition, _ expected: DSBackdropSource) {
		#expect(WeatherDesignMapping.backdrop(for: condition) == expected)
	}
}
