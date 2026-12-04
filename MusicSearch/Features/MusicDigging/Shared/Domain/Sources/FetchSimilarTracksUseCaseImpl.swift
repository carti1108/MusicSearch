//
//  FetchSimilarTracksUseCaseImpl.swift
//  MusicSearch
//
//  Created by Kiseok on 12/7/25.
//

import MSDomain

import Foundation

public protocol FetchSimilarTracksUseCase: Sendable {
	func execute(targetTrack: Track) async throws -> [Track]
}

public struct FetchSimilarTracksUseCaseImpl: FetchSimilarTracksUseCase {

	private let similarTracksRepository: SimilarTracksRepository

	public init(similarTracksRepository: SimilarTracksRepository) {
		self.similarTracksRepository = similarTracksRepository
	}

	// 서버가 고른 앱 기준으로 이미지·링크를 이미 붙여 주므로 앱에서 다시 보강하지 않는다 (WTR-011)
	public func execute(targetTrack: Track) async throws -> [Track] {
		try await self.similarTracksRepository.fetchSimilarTracks(to: targetTrack)
	}
}
