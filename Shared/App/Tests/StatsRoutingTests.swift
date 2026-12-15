import RIBs
import SharedAppRoot
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureStatsInterface
import SharedTimeTesting
import Testing

private let alison = makeItem(id: "alison", artist: "Slowdive", genreIDs: ["shoegaze"], listenDate: utc(2026, 4, 1))

/// 통계 탭 연결(ARC-024): 네 번째 탭, 아티스트 기록 목록 시트, 아카이브로 이동.
@MainActor
final class StatsRoutingTests {
    private let factory = FakeAppViewFactory()
    private var app: AppRoot<FakeAppViewFactory>?

    private var root: FakeRootView { factory.root }

    private func start(items: [ArchiveItem] = [alison]) async {
        let (environment, _) = makeEnvironment(items: items)
        let app = AppRoot(viewFactory: factory, environment: environment)
        app.start(host: FakeHost())
        self.app = app
        await stats(.appeared)
        // 저장소(actor)를 다녀와 통계가 그려질 때까지 기다린다.
        for _ in 0..<20 where factory.stats.views[0].state == .loading {
            await runCurrent()
        }
    }

    private func stats(_ action: StatsViewAction) async {
        factory.stats.views[0].onAction?(action)
        await runCurrent()
    }

    private func folderDetail(_ action: ArchiveFolderDetailViewAction) async {
        factory.folderDetails.views.last?.onAction?(action)
        await runCurrent()
    }

    @Test func 앱이시작하면_통계탭을붙이는지() async {
        // given / when
        await start()

        // then
        #expect(root.children(in: .tab(.stats)).count == 1)
    }

    @Test func 통계에서_아티스트를누르면_그아티스트기록목록을시트로여는지() async {
        // given
        await start()

        // when
        await stats(.artistTapped(key: ArtistName.key("Slowdive")))
        await folderDetail(.appeared)

        // then
        #expect(root.children(in: .modal).count == 1)
        #expect(factory.folderDetails.presentations == [.sheet])
        #expect(factory.folderDetails.views.last?.state?.items?.map(\.id) == [alison.id])
    }

    @Test func 아티스트기록시트가열려있을때_닫기를누르면_시트만내리는지() async {
        // given
        await start()
        await stats(.artistTapped(key: ArtistName.key("Slowdive")))

        // when
        await folderDetail(.closeTapped)

        // then
        #expect(root.children(in: .modal).isEmpty)
    }

    @Test func 아티스트기록시트가열려있을때_뒤로가기를누르면_시트를내리는지() async {
        // given
        await start()
        await stats(.artistTapped(key: ArtistName.key("Slowdive")))

        // when
        let handled = app?.handleBackPress()

        // then
        #expect(handled == true)
        #expect(root.children(in: .modal).isEmpty)
    }

    @Test func 기록이없을때_아카이브로이동을누르면_아카이브탭을고르는지() async {
        // given
        await start(items: [])

        // when
        await stats(.goToArchiveTapped)

        // then
        #expect(root.selectedTab == .archive)
    }
}
