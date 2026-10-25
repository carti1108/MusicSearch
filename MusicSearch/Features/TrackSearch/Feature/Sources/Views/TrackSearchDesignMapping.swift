//
//  TrackSearchDesignMapping.swift
//  MusicSearch
//

import MSDesignSystem
import MSDomain

/// 검색 결과를 디자인 시스템 입력으로 바꾼다.
enum TrackSearchDesignMapping {
	/// 재생 중이 보관됨보다 우선한다.
	static func state(isPreviewing: Bool, isArchived: Bool) -> DSTrackPlaybackState {
		if isPreviewing { return .playing }
		if isArchived { return .saved }
		return .default
	}

	static func artwork(for track: Track) -> DSArtworkSource {
		.remote(track.thumbnailURL ?? track.imageURL)
	}
}
