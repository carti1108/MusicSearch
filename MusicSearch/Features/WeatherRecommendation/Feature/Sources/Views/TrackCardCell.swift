//
//  TrackCardCell.swift
//  MusicSearch
//
//  Created by Kiseok on 12/8/25.
//

import UIKit
import SwiftUI
import MSDesignSystem
import MSDomain
import MSUtil

/// 날씨 추천 캐러셀 카드. 화면은 `DSTrackCard` caption large가 그리고, 회전·축소는 레이아웃이 맡는다.
final class TrackCardCell: UICollectionViewCell, ReuseIdentifiable {
	func configure(with track: Track) {
		self.contentConfiguration = UIHostingConfiguration {
			DSTrackCard(
				title: track.title,
				subtitle: track.artist,
				artwork: .remote(track.imageURL),
				layout: .caption,
				size: .large
			)
			.frame(maxHeight: .infinity, alignment: .top)
		}
		.margins(.horizontal, 0)
		.margins(.vertical, DSSpacing.md)
	}
}
