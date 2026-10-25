//
//  WeatherDesignMapping.swift
//  MusicSearch
//

import MSDesignSystem
import WeatherRecommendationDomain

/// 날씨 상태를 디자인 시스템 입력으로 바꾼다.
enum WeatherDesignMapping {
	/// WTR-008: 상태별 그라데이션. unknown은 기본 배경.
	static func backdrop(for condition: WeatherCondition) -> DSBackdropSource {
		switch condition {
		case .clear: .weather(.clear)
		case .clouds, .atmosphere: .weather(.clouds)
		case .rain, .drizzle: .weather(.rain)
		case .thunderstorm: .weather(.thunderstorm)
		case .snow: .weather(.snow)
		case .unknown: .dark
		}
	}
}
