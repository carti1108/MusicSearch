//
//  TrackListCell.swift
//  MusicSearch
//
//  Created by Kiseok on 12/12/25.
//

import UIKit
import SwiftUI
import MSDesignSystem
import MSDomain
import MSUtil

/// 검색 결과 행 (SRC-011). 화면은 `DSTrackRow`가 그린다.
final class TrackListCell: UICollectionViewCell, ReuseIdentifiable {
	/// 재생 중·보관됨은 이슈 #4·#5에서 연결한다. 그 전까지는 둘 다 false.
	func configure(with track: Track, isPreviewing: Bool = false, isArchived: Bool = false) {
		self.contentConfiguration = UIHostingConfiguration {
			DSTrackRow(
				title: track.title,
				subtitle: track.artist,
				artwork: TrackSearchDesignMapping.artwork(for: track),
				size: .regular,
				state: TrackSearchDesignMapping.state(isPreviewing: isPreviewing, isArchived: isArchived),
				showsMore: false
			)
		}
		.margins(.horizontal, DSSpacing.md)
		.margins(.vertical, DSSpacing.xxs)
	}
}
