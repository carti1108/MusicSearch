import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureStats
import SharedFeatureStatsInterface
import SharedFeatureStatsTesting
import SharedPresentationTesting
import SharedTimeTesting
import Testing

/// 통계 탭(ARC-024).
@MainActor
final class StatsInteractorTests {
    private let repository = InMemoryArchiveRepository(items: [
        makeItem(id: "1", artist: "Slowdive", genreIDs: ["shoegaze"], listenDate: utc(2026, 1, 1)),
        makeItem(id: "2", artist: "Slowdive feat. Ride", genreIDs: ["shoegaze"], listenDate: utc(2026, 2, 1)),
    ])
    private let views = FakeStatsViewFactory()
    private let listener = FakeStatsListener()
    private let parent = TestParentRouter()
    private var router: (any StatsRouting)?

    private var view: FakeStatsView { views.views[0] }

    private func open() async {
        let dependency = FakeStatsDependency(fetchArtistStatsUseCase: FetchArtistStatsUseCaseImpl(repository: repository))
        let router = StatsBuilder(dependency: dependency, viewFactory: views).build(listener: listener)
        parent.attach(router)
        self.router = router
        await send(.appeared)
    }

    private func send(_ action: StatsViewAction) async {
        let rendered = view.states.count
        view.onAction?(action)
        await settle(after: rendered)
    }

    /// 저장소(actor)를 다녀오는 데 걸리는 만큼 기다린다. 새 상태가 그려지면 멈춘다.
    private func settle(after rendered: Int) async {
        for _ in 0..<20 where view.states.count == rendered {
            await runCurrent()
        }
    }

    @Test func 화면을만들면_불러오는중을그리는지() {
        // given / when
        let dependency = FakeStatsDependency(fetchArtistStatsUseCase: FetchArtistStatsUseCaseImpl(repository: repository))
        parent.attach(StatsBuilder(dependency: dependency, viewFactory: views).build(listener: listener))

        // then
        #expect(view.state == .loading)
    }

    @Test func 기록이있을때_화면이나타나면_요약과순위를그리는지() async {
        // given / when
        await open()

        // then
        guard case .ranked(let summary) = view.state else {
            Issue.record("순위가 그려지지 않았다")
            return
        }
        #expect(summary.totalCount == 2)
        #expect(summary.artistCount == 2)
        #expect(summary.topGenreName == "shoegaze")
        #expect(summary.artists.map(\.displayName) == ["Slowdive", "Ride"])
    }

    @Test func 기록이없을때_화면이나타나면_빈상태를그리는지() async {
        // given
        for id in ["1", "2"] { try? await repository.delete(id: ArchiveItemID(id)) }

        // when
        await open()

        // then
        #expect(view.state == .empty)
    }

    @Test func 기록이바뀌었을때_부모가새로고침하면_다시세는지() async throws {
        // given
        await open()
        try await repository.delete(id: ArchiveItemID("2"))

        // when
        let rendered = view.states.count
        router?.refresh()
        await settle(after: rendered)

        // then
        guard case .ranked(let summary) = view.state else {
            Issue.record("순위가 그려지지 않았다")
            return
        }
        #expect(summary.artists.map(\.displayName) == ["Slowdive"])
    }

    @Test func 순위가있을때_아티스트를누르면_그아티스트폴더를부모에알리는지() async {
        // given
        await open()

        // when
        await send(.artistTapped(key: ArtistName.key("Slowdive")))

        // then
        #expect(listener.selectedFolders == [FolderItem(title: "Slowdive", subtitle: "2 곡", type: .artist(key: "slowdive"))])
    }

    @Test func 순위에없는아티스트일때_누르면_알리지않는지() async {
        // given
        await open()

        // when
        await send(.artistTapped(key: "nobody"))

        // then
        #expect(listener.selectedFolders.isEmpty)
    }

    @Test func 빈상태일때_아카이브로이동을누르면_부모에알리는지() async {
        // given
        await open()

        // when
        await send(.goToArchiveTapped)

        // then
        #expect(listener.goToArchiveCount == 1)
    }
}
