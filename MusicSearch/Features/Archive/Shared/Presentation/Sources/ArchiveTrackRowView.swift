//
//  ArchiveTrackRowView.swift
//  MusicSearch
//

import SwiftUI
import MSDesignSystem
import ArchiveDomain

/// 보관함 목록 한 줄. 메인과 폴더 상세가 같은 모양을 쓴다.
public struct ArchiveTrackRowView: View {
	private let track: ArchivedTrack

	public init(track: ArchivedTrack) {
		self.track = track
	}

	public var body: some View {
		DSTrackRow(
			title: self.track.title,
			subtitle: self.track.artist,
			artwork: ArchiveDesignMapping.artwork(for: self.track),
			size: .regular,
			meta: ArchiveDesignMapping.meta(for: self.track),
			showsMore: false
		)
	}
}
