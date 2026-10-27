//
//  FetchSimilarTracksUseCaseTests.swift
//  MusicSearchTests
//

import MSDomain

import Foundation
import Testing
import MusicDiggingDomain

struct FetchSimilarTracksUseCaseTests {

	private final class StubSimilarTracksRepository: SimilarTracksRepository, @unchecked Sendable {
		var result: Result<[Track], Error>
		private(set) var receivedSeeds: [Track] = []

		init(result: Result<[Track], Error>) {
			self.result = result
		}

		func fetchSimilarTracks(to track: Track) async throws -> [Track] {
			self.receivedSeeds.append(track)
			return try self.result.get()
		}
	}

	@Test("시드 곡으로 서버 추천을 받아 그대로 돌려준다 (서버가 이미 보강, WTR-011)")
	func returnsRepositoryTracks() async throws {
		// Given
		let seed = Track(title: "Seed", artist: "Artist", imageURL: nil)
		let recommended = [Track(title: "Next", artist: "Other", imageURL: nil)]
		let repository = StubSimilarTracksRepository(result: .success(recommended))
		let sut = FetchSimilarTracksUseCaseImpl(similarTracksRepository: repository)

		// When
		let tracks = try await sut.execute(targetTrack: seed)

		// Then
		#expect(tracks == recommended)
		#expect(repository.receivedSeeds == [seed])
	}

	@Test("저장소 오류를 그대로 던진다")
	func rethrowsRepositoryError() async {
		// Given
		let repository = StubSimilarTracksRepository(result: .failure(SimilarTracksError.networkError("offline")))
		let sut = FetchSimilarTracksUseCaseImpl(similarTracksRepository: repository)

		// When, Then
		await #expect(throws: SimilarTracksError.networkError("offline")) {
			try await sut.execute(targetTrack: Track(title: "Seed", artist: "Artist", imageURL: nil))
		}
	}
}
