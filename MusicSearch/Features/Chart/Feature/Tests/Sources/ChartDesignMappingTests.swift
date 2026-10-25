//
//  ChartDesignMappingTests.swift
//  MusicSearchTests
//

import Foundation
import Testing
import MSDesignSystem
@testable import FeatureChart

@Suite struct ChartDesignMappingTests {
	private func item(rank: Int, trend: Int, image: URL? = nil, thumbnail: URL? = nil) -> ChartItem {
		ChartItem(
			id: "\(rank)",
			rank: rank,
			title: "Hype Boy",
			subtitle: "NewJeans",
			imageURL: image,
			thumbnailURL: thumbnail,
			type: .tracks,
			trend: trend
		)
	}

	@Test func risingTrend() {
		#expect(ChartDesignMapping.trend(for: item(rank: 4, trend: 3)) == .up(3))
	}

	@Test func fallingTrend() {
		#expect(ChartDesignMapping.trend(for: item(rank: 5, trend: -2)) == .down(2))
	}

	@Test func zeroTrendIsFlat() {
		#expect(ChartDesignMapping.trend(for: item(rank: 6, trend: 0)) == .flat)
	}

	@Test func podiumOnlyTopThree() {
		#expect(ChartDesignMapping.podiumPlace(for: item(rank: 1, trend: 0)) == .first)
		#expect(ChartDesignMapping.podiumPlace(for: item(rank: 3, trend: 0)) == .third)
		#expect(ChartDesignMapping.podiumPlace(for: item(rank: 4, trend: 0)) == nil)
	}

	@Test func listPrefersThumbnail() {
		let image = URL(string: "https://a.test/large.jpg")
		let thumbnail = URL(string: "https://a.test/small.jpg")
		#expect(ChartDesignMapping.artwork(for: item(rank: 4, trend: 0, image: image, thumbnail: thumbnail), preferThumbnail: true) == .remote(thumbnail))
		#expect(ChartDesignMapping.artwork(for: item(rank: 1, trend: 0, image: image, thumbnail: thumbnail), preferThumbnail: false) == .remote(image))
	}

	@Test func fallsBackWhenOneURLIsMissing() {
		let image = URL(string: "https://a.test/large.jpg")
		#expect(ChartDesignMapping.artwork(for: item(rank: 4, trend: 0, image: image), preferThumbnail: true) == .remote(image))
	}
}
