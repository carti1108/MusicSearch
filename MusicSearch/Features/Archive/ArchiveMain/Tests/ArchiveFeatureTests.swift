//
//  ArchiveFeatureTests.swift
//  MusicSearch
//
//  Created by Kiseok on 6/30/26.
//

import Foundation
import Testing
import ComposableArchitecture
import ArchiveDomain
import ArchiveSharedTesting
import FeatureArchiveTesting
import FeatureAddArchive
import FeatureArchiveSearch
import FeatureArchiveFolder
@testable import FeatureArchive

@MainActor
struct ArchiveFeatureTests {
    @Test func testOnAppear() async {
        let expectedTracks = [
            ArchivedTrack.stub(title: "A", artist: "B", genres: ["Pop"]),
            ArchivedTrack.stub(title: "C", artist: "D", genres: ["Pop"]),
            ArchivedTrack.stub(title: "E", artist: "F", genres: ["Rock"])
        ]

        let store = TestStore(initialState: ArchiveFeature.State()) {
            ArchiveFeature()
        } withDependencies: {
            $0.archiveRepository = MockArchiveRepository(tracks: expectedTracks)
        }

        await store.send(.onAppear)
        await store.receive(\.loadDataResponse) {
            $0.recentTracks = expectedTracks
            $0.totalTracksCount = 3
            $0.availableGenres = ["Pop", "Rock"]
            $0.topGenreName = "Pop"
        }
    }

    @Test func testOnDeleteTapped() async {
        let expectedTracks = [
            ArchivedTrack.stub(title: "A", artist: "B", genres: ["Pop"])
        ]

        let mockRepository = MockArchiveRepository(tracks: expectedTracks)

        var initialState = ArchiveFeature.State()
        initialState.recentTracks = expectedTracks
        initialState.totalTracksCount = expectedTracks.count

        let store = TestStore(initialState: initialState) {
            ArchiveFeature()
        } withDependencies: {
            $0.archiveRepository = mockRepository
        }

        // 삭제는 낙관적 업데이트라 send 시점에 상태가 바로 바뀌고, 성공하면 재조회(onAppear)는 일어나지 않는다.
        await store.send(.onDeleteTapped(track: expectedTracks[0])) {
            $0.recentTracks = []
            $0.totalTracksCount = 0
        }
        await store.finish()
        #expect(mockRepository.tracks.isEmpty)
    }

    @Test func testOnAddTapped() async {
        let store = TestStore(initialState: ArchiveFeature.State()) {
            ArchiveFeature()
        } withDependencies: {
            $0.archiveRepository = MockArchiveRepository(tracks: [])
        }

        // AddArchiveFeature.State는 기본값으로 Date()를 만들어 매번 달라지므로 destination 종류만 확인한다.
        store.exhaustivity = .off
        await store.send(.onAddTapped)
        guard case .addArchive = store.state.destination else {
            Issue.record("addArchive destination이 아닙니다: \(String(describing: store.state.destination))")
            return
        }
    }

    @Test func testOnSearchTapped() async {
        let store = TestStore(initialState: ArchiveFeature.State()) {
            ArchiveFeature()
        } withDependencies: {
            $0.archiveRepository = MockArchiveRepository(tracks: [])
        }

        await store.send(.onSearchTapped) { state in
            state.path.append(.search(ArchiveSearchFeature.State()))
        }
    }

    @Test func testOnFolderTapped() async {
        let store = TestStore(initialState: ArchiveFeature.State()) {
            ArchiveFeature()
        } withDependencies: {
            $0.archiveRepository = MockArchiveRepository(tracks: [])
        }

        await store.send(.onFolderTapped) { state in
            state.path.append(.folder(ArchiveFolderFeature.State()))
        }
    }
}
