import IOSScreens
import RIBsUIKit
import SharedAppRoot
import SharedArchiveTesting
import SharedCommonDomain
import SharedGenreMapTesting
import SharedNetworkTesting
import SharedTimeTesting
import Testing
import UIKit

/// Shared `AppRoot`을 iOS 화면 팩토리로 시작한다(#43). 포트는 Shared 대역이다.
@MainActor
final class AppRootAssemblyTests {
    private let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))

    private func makeEnvironment() -> AppEnvironment {
        let check = StubCheckMusicAuthorizationUseCase(isAuthorized: true)
        return AppEnvironment(
            archiveLocalDataSource: InMemoryArchiveLocalDataSource(),
            crateLocalDataSource: InMemoryCrateLocalDataSource(),
            backendTransport: StubTransport([]),
            iTunesTransport: StubTransport([]),
            deviceRegion: "KR",
            genreMapCache: InMemoryGenreMapCache(),
            bundledGenreMapNodes: [],
            musicAppPreference: StubMusicAppPreference(),
            appearancePreference: StubAppearancePreference(),
            archiveDisplayPreference: StubArchiveDisplayPreference(),
            checklistPreference: StubChecklistPreference(),
            archiveCalendar: FixedOffsetArchiveCalendar(offsetSeconds: 0, now: Timestamp(secondsSince1970: 1_000)),
            archiveItemIDGenerator: SequentialArchiveItemIDGenerator(),
            musicPlaylistService: FakeMusicPlaylistService(),
            checkMusicAuthorizationUseCase: check,
            authorizeMusicUseCase: StubAuthorizeMusicUseCase(check: check),
            disconnectMusicUseCase: StubDisconnectMusicUseCase(check: check),
            fetchMusicAccountNameUseCase: StubFetchMusicAccountNameUseCase(),
            audioPreviewPlayer: FakeAudioPreviewPlayer(),
            musicRecognizer: nil,
            sleeper: ManualSleeper()
        )
    }

    @Test func 앱을시작하면_창에네탭을붙이고아카이브를보이는지() throws {
        // given
        let root = AppRoot(viewFactory: IOSViewFactory(), environment: makeEnvironment())

        // when
        root.start(host: WindowViewHost(window: window))

        // then
        let shell = try #require(window.rootViewController as? RootViewController)
        #expect(shell.viewControllers?.count == 4)
        #expect(shell.selectedIndex == 0)
        #expect(RootTab.allCases.allSatisfy { shell.navigation(for: $0).viewControllers.count == 1 })
        root.stop()
    }
}
