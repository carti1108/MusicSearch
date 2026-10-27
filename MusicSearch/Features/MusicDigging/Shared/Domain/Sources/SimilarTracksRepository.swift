//
//  SimilarTracksRepository.swift
//  MusicSearch
//

import MSDomain

/// 시드 곡과 비슷한 곡. 출처는 백엔드 `GET /api/v1/curation/similar` (DIG-001)
public protocol SimilarTracksRepository: Sendable {
	func fetchSimilarTracks(to track: Track) async throws -> [Track]
}
