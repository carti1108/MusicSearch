//
//  WeatherTagMapperTests.swift
//  MusicSearchTests
//
//  Created by Kiseok on 10/17/26.
//

import Testing
@testable import WeatherRecommendationDomain

@Suite("WeatherTagMapper - WTR-004 날씨별 무드 태그 매핑")
struct WeatherTagMapperTests {

	/// WTR-004 정책 표의 날씨별 후보 풀
	static let policyPools: [(WeatherCondition, [String])] = [
		(.clear, ["pop", "dance", "summer", "happy", "driving"]),
		(.rain, ["jazz", "blues", "lofi", "piano", "sad"]),
		(.drizzle, ["jazz", "blues", "lofi", "piano", "sad"]),
		(.clouds, ["indie", "chill", "acoustic", "r-n-b"]),
		(.snow, ["acoustic", "classical", "warm", "winter"]),
		(.thunderstorm, ["rock", "metal", "dark ambient", "storm"]),
		(.atmosphere, ["dream pop", "shoegaze", "ambient", "electronic"]),
		(.unknown, ["pop"])
	]

	@Test("날씨별 후보 풀이 WTR-004 정책 표와 일치하는가", arguments: policyPools)
	func candidatesMatchPolicy(condition: WeatherCondition, expected: [String]) {
		// Given
		let sut = WeatherTagMapper()

		// When
		let candidates = sut.candidates(for: condition)

		// Then
		#expect(candidates == expected)
	}

	@Test("map 결과가 항상 해당 날씨의 후보 풀 안에 있는가", arguments: policyPools)
	func mapReturnsTagWithinPool(condition: WeatherCondition, expected: [String]) {
		// Given
		let sut = WeatherTagMapper()

		// When
		let tags = (0..<100).map { _ in sut.map(condition: condition) }

		// Then
		#expect(tags.allSatisfy { expected.contains($0) })
	}

	@Test("unknown 상태는 항상 pop을 반환하는가")
	func unknownAlwaysReturnsPop() {
		// Given
		let sut = WeatherTagMapper()

		// When
		let tags = Set((0..<20).map { _ in sut.map(condition: .unknown) })

		// Then
		#expect(tags == ["pop"])
	}
}
