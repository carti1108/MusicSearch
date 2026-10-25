//
//  ArchiveDesignMapping.swift
//  MusicSearch
//

import MSDesignSystem
import ArchiveDomain

/// 보관한 곡을 디자인 시스템 입력으로 바꾼다. 메인·폴더 상세·검색이 함께 쓴다.
public enum ArchiveDesignMapping {
	/// 장르가 없으면 표시할 라벨 (예전 데이터 대비)
	static let fallbackGenre = "기타"

	/// 첫 장르와 나머지 개수(`R&B +2`), 평점은 그대로.
	public static func meta(for track: ArchivedTrack) -> DSTrackRowMeta {
		DSTrackRowMeta(genre: self.genreLabel(for: track.genres), rating: track.rating)
	}

	/// 보관한 곡은 직접 고른 커버만 있다. 없으면 기본 음표.
	public static func artwork(for track: ArchivedTrack) -> DSArtworkSource {
		.data(track.coverImageData)
	}

	private static func genreLabel(for genres: [String]) -> String {
		guard let first = genres.first else { return self.fallbackGenre }
		return genres.count > 1 ? "\(first) +\(genres.count - 1)" : first
	}
}
