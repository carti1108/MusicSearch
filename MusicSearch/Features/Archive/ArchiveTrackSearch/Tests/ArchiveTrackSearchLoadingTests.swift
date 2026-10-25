//
//  ArchiveTrackSearchLoadingTests.swift
//  MusicSearch
//

import Testing
import ComposableArchitecture
import FeatureTrackSearchTesting
@testable import FeatureArchiveTrackSearch

/// 검색어를 비우면(지우기 ×·직접 삭제) 진행 중 검색이 취소되고 로딩 표시도 꺼져야 한다.
@MainActor
@Suite struct ArchiveTrackSearchLoadingTests {
	private func makeStore() -> TestStoreOf<ArchiveTrackSearchFeature> {
		TestStore(initialState: ArchiveTrackSearchFeature.State()) {
			ArchiveTrackSearchFeature()
		} withDependencies: {
			$0.continuousClock = TestClock()
			$0.searchTracksUseCase = MockSearchTracksUseCase()
		}
	}

	@Test func emptyingQueryStopsLoading() async {
		let store = self.makeStore()
		await store.send(.binding(.set(\.query, "a"))) {
			$0.query = "a"
			$0.isLoading = true
		}
		await store.send(.binding(.set(\.query, ""))) {
			$0.query = ""
			$0.isLoading = false
		}
	}

	@Test func clearButtonStopsLoading() async {
		let store = self.makeStore()
		await store.send(.binding(.set(\.query, "a"))) {
			$0.query = "a"
			$0.isLoading = true
		}
		await store.send(.clearQueryTapped) {
			$0.query = ""
			$0.isLoading = false
		}
	}
}
