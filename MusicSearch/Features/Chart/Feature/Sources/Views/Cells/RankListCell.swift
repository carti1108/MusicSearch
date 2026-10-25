//
//  RankListCell.swift
//  MusicSearch
//
//  Created by Kiseok on 12/13/25.
//

import UIKit
import SwiftUI
import MSDesignSystem

/// 차트 4위 이하 행 (CHT-012). 화면은 `DSTrackRow`가 그린다.
final class RankListCell: UICollectionViewCell {
	static let identifier = "RankListCell"

	func configure(with item: ChartItem) {
		self.contentConfiguration = UIHostingConfiguration {
			DSTrackRow(
				title: item.title,
				subtitle: item.subtitle,
				artwork: ChartDesignMapping.artwork(for: item, preferThumbnail: true),
				size: .compact,
				rank: item.rank,
				trend: ChartDesignMapping.trend(for: item),
				showsMore: false
			)
		}
		.margins(.horizontal, DSSpacing.md)
		.margins(.vertical, DSSpacing.xxs)
	}
}
