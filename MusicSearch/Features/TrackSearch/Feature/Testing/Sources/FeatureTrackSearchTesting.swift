//
//  FeatureTrackSearchTesting.swift
//  MusicSearch
//
//  Created by Kiseok on 6/30/26.
//

import FeatureMusicDiggingInterface
import FeatureMusicDiggingTesting
import FeatureTrackSearchInterface
import Foundation
import MSDomain
import MSTesting
import MSUtil
import MusicDiggingDomain
import TrackSearchDomain

@MainActor
public final class MockSearchTracksUseCase: SearchTracksUseCase {
	public var result: (tracks: [Track], totalResults: Int) = ([], 0)
	public var errorToThrow: Error?
	public var delay: TimeInterval?
	public var executeCallCount = 0
	public var lastQuery: String?
	public var lastLimit: Int?
	public var lastOffset: Int?

	public init() {}

	public func execute(
		query: String,
		limit: Int,
		offset: Int
	) async throws -> (tracks: [Track], totalResults: Int) {
		self.executeCallCount += 1
		self.lastQuery = query
		self.lastLimit = limit
		self.lastOffset = offset

		if let delay = delay {
			try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
		}

		if let error = self.errorToThrow {
			throw error
		}

		return self.result
	}
}

@MainActor
public final class MockTrackSearchListener: TrackSearchListener {
	public init() {}
}

@MainActor
public final class MockTrackSearchDependency: TrackSearchDependency {
	public let searchTracksUseCase: SearchTracksUseCase
	public let fetchTracksByTagUseCase: FetchTracksByTagUseCase
	public let fetchSimilarTracksUseCase: FetchSimilarTracksUseCase
	public let fetchTrackDeepLinkUseCase: FetchTrackDeepLinkUseCase
	public let urlOpener: URLOpening
	public let musicDiggingBuilder: MusicDiggingBuildable

	public init(
		searchTracksUseCase: SearchTracksUseCase,
		fetchTracksByTagUseCase: FetchTracksByTagUseCase,
		fetchSimilarTracksUseCase: FetchSimilarTracksUseCase,
		fetchTrackDeepLinkUseCase: FetchTrackDeepLinkUseCase,
		urlOpener: URLOpening? = nil,
		musicDiggingBuilder: MusicDiggingBuildable? = nil
	) {
		self.searchTracksUseCase = searchTracksUseCase
		self.fetchTracksByTagUseCase = fetchTracksByTagUseCase
		self.fetchSimilarTracksUseCase = fetchSimilarTracksUseCase
		self.fetchTrackDeepLinkUseCase = fetchTrackDeepLinkUseCase
		self.urlOpener = urlOpener ?? MockURLOpener()
		self.musicDiggingBuilder = musicDiggingBuilder ?? MusicDiggingBuilderSpy()
	}
}

@MainActor
public final class MockFetchTracksByTagUseCase: FetchTracksByTagUseCase {
	public init() {}
	public func execute(tag: String) async throws -> [Track] { [] }
}

