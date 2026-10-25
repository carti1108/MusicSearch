//
//  PodiumCell.swift
//  MusicSearch
//
//  Created by Kiseok on 12/13/25.
//

import UIKit
import SwiftUI
import MSDesignSystem

/// 차트 1~3위 셀. 화면은 `DSPodiumCard`가 그리고, 1위를 크고 높게 놓는 배치만 셀이 맡는다.
final class PodiumCell: UICollectionViewCell {
	static let identifier = "PodiumCell"

	func configure(with item: ChartItem) {
		guard let place = ChartDesignMapping.podiumPlace(for: item) else {
			self.contentConfiguration = nil
			return
		}
		self.contentConfiguration = UIHostingConfiguration {
			DSPodiumCard(
				place: place,
				name: item.title,
				artwork: ChartDesignMapping.artwork(for: item, preferThumbnail: false),
				trend: ChartDesignMapping.trend(for: item)
			)
			.scaleEffect(place.layoutScale)
			.offset(y: place.verticalOffset)
			.frame(maxWidth: .infinity, maxHeight: .infinity)
		}
		.margins(.all, 0)
	}
}
