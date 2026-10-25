//
//  ChartDesignMapping.swift
//  MusicSearch
//

import Foundation
import MSDesignSystem

/// 차트 모델을 디자인 시스템 컴포넌트 입력으로 바꾼다.
enum ChartDesignMapping {
	static func trend(for item: ChartItem) -> DSTrend {
		DSTrend(delta: item.trend)
	}

	/// 포디움에 오르는 1~3위만 자리가 있다.
	static func podiumPlace(for item: ChartItem) -> DSPodiumPlace? {
		DSPodiumPlace(rawValue: item.rank)
	}

	/// 포디움은 큰 이미지, 순위 행은 썸네일을 먼저 쓴다.
	static func artwork(for item: ChartItem, preferThumbnail: Bool) -> DSArtworkSource {
		let url = preferThumbnail ? (item.thumbnailURL ?? item.imageURL) : (item.imageURL ?? item.thumbnailURL)
		return .remote(url)
	}
}
