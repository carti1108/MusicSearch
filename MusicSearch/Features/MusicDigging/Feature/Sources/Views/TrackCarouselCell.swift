//
//  TrackCarouselCell.swift
//  MusicSearch
//
//  Created by Kiseok on 12/11/25.
//

import UIKit
import SwiftUI
import MSDesignSystem
import MSDomain
import MSUtil

/// 추천 캐러셀 카드. 화면은 `DSTrackCard` overlay medium이 그리고, 회전·축소는 레이아웃이 맡는다.
final class TrackCarouselCell: UICollectionViewCell, ReuseIdentifiable {
	func configure(with track: Track) {
		self.contentConfiguration = UIHostingConfiguration {
			DSTrackCard(
				title: track.title,
				subtitle: track.artist,
				artwork: .remote(track.imageURL),
				layout: .overlay,
				size: .medium
			)
		}
		.margins(.all, 0)
	}
}
