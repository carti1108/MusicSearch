//
//  WeatherLayoutTests.swift
//  MusicSearchTests
//

import UIKit
import MSDesignSystem
import Testing
import MSDomain
import WeatherRecommendationDomain
@testable import FeatureWeatherRecommendation

@MainActor
@Suite struct WeatherLayoutTests {
	/// 접근성 큰 글자에서도 날씨 정보(아이콘·온도·상태·지역)가 날씨 영역 안에 들어가야 아래 섹션 제목과 겹치지 않는다.
	@Test func weatherInfoFitsAtAccessibilitySizes() {
		let viewController = WeatherRecommendationViewController()
		viewController.traitOverrides.preferredContentSizeCategory = .accessibilityExtraExtraExtraLarge
		let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
		window.rootViewController = viewController
		window.makeKeyAndVisible()

		let weather = Weather(temperature: 24.5, condition: .clear, description: "맑음", iconCode: "01d", cityName: "Seoul")
		viewController.update(weather: weather, tracks: [])
		viewController.view.layoutIfNeeded()

		let container = viewController.weatherContainerView
		let stack = viewController.weatherInfoStack
		#expect(stack.frame.height <= container.bounds.height)
		#expect(stack.frame.minY >= 0)
	}

	/// 첫 로딩 전 숨겨진 섹션 제목은 자리를 차지하지 않는다 (날씨 영역과 캐러셀 사이는 간격만).
	@Test func hiddenSectionHeaderTakesNoSpace() {
		let viewController = WeatherRecommendationViewController()
		let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
		window.rootViewController = viewController
		window.makeKeyAndVisible()
		viewController.view.layoutIfNeeded()

		let gap = viewController.collectionView.frame.minY - viewController.weatherContainerView.frame.maxY
		#expect(gap <= DSSpacing.xl + DSSpacing.md + 1)
	}
}
