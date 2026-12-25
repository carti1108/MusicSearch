import Foundation
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureArchiveEditorTesting
import SharedGenreMapDomain
import SharedGenreMapTesting
import SharedSearchDomain
import SharedSearchTesting

/// 기록 시트 Example 조립. mock 데이터는 각 영역 Testing의 `mocks`를 쓴다.
@MainActor
enum ArchiveEditorExampleData {
    static let searchedTrack = CatalogTrack.mocks[0]
    static let searchedAlbum = CatalogAlbum.mocks[0]
    static let savedItem = ArchiveItem.mocks[1]

    /// 크레이트에 담은 곡. 발견 경로가 읽기 전용으로 보인다(DIG-005-E).
    static let crateItem = makeCrateItem(
        id: "crate-sample",
        track: CrateTrack(title: "Rutti", artist: "Slowdive", albumTitle: "Pygmalion"),
        discoveryPath: DiscoveryPath(originTitle: "Alison", originArtist: "Slowdive", clue: "이 아티스트의 다른 앨범")
    )

    /// 메뉴에서 바꾸는 듣기 앱(ARC-023).
    static let musicApps = StubMusicAppPreference()

    static func makeDependency() -> FakeArchiveEditorDependency {
        let repository = InMemoryArchiveRepository(items: ArchiveItem.mocks)
        let calendar = FixedOffsetArchiveCalendar(
            offsetSeconds: koreaOffsetSeconds,
            now: Timestamp(secondsSince1970: Date().timeIntervalSince1970)
        )
        let saveArchiveItem = SaveArchiveItemUseCaseImpl(
            repository: repository,
            idGenerator: SequentialArchiveItemIDGenerator(),
            calendar: calendar
        )
        return FakeArchiveEditorDependency(
            saveArchiveItemUseCase: saveArchiveItem,
            recordCrateItemUseCase: RecordCrateItemUseCaseImpl(
                saveArchiveItemUseCase: saveArchiveItem,
                crateRepository: InMemoryCrateRepository(items: [crateItem])
            ),
            suggestGenresUseCase: SuggestGenresUseCaseImpl(
                repository: FakeGenreSuggestionRepository(suggest: .success(GenreSuggestion.mocks))
            ),
            fetchAlbumTracksUseCase: FetchAlbumTracksUseCaseImpl(
                catalog: FakeMusicCatalog(albumTracks: .success(CatalogTrack.souvlakiTracks))
            ),
            fetchGenreMapUseCase: FetchGenreMapUseCaseImpl(
                repository: FakeGenreMapRepository(genreMap: .success(GenreMapNode.mocks)),
                cache: InMemoryGenreMapCache(),
                bundledNodes: []
            ),
            fetchArchiveTagsUseCase: FetchArchiveTagsUseCaseImpl(repository: InMemoryArchiveRepository(items: [
                ArchiveItem(
                    id: ArchiveItemID("tag-sample"), kind: .track, title: "Alison", artist: "Slowdive",
                    genreIDs: ["shoegaze"], tags: ["#새벽", "#드라이브"], rating: 4, listenDate: Timestamp(secondsSince1970: 0)
                ),
            ])),
            archiveCalendar: calendar,
            fetchChecklistUseCase: FetchChecklistUseCaseImpl(preference: StubChecklistPreference()),
            musicAppPreference: musicApps,
            deleteArchiveItemUseCase: DeleteArchiveItemUseCaseImpl(repository: repository),
            // 미리듣기(COM-009): mock 곡과 제목·아티스트가 같으면 재생 상태로, 아니면 안내 토스트로 간다.
            findPreviewURLUseCase: FindPreviewURLUseCaseImpl(catalog: FakeMusicCatalog(tracks: .success(CatalogTrack.mocks))),
            audioPreviewPlayer: FakeAudioPreviewPlayer()
        )
    }

    private static let koreaOffsetSeconds = 9 * 3_600
}
