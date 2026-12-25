import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureSettings
import SharedFeatureSettingsInterface
import SharedFeatureSettingsTesting
import SharedPresentationTesting
import SharedTimeTesting
import Testing

/// 설정 화면(SET-001 음악 앱 계정 연결, SET-002 음악 앱 선택).
@MainActor
final class SettingsInteractorTests {
    private let views = FakeSettingsViewFactory()
    private let listener = FakeSettingsListener()
    private let parent = TestParentRouter()
    private let preference = StubMusicAppPreference(selectedApp: .appleMusic)
    private let appearance = StubAppearancePreference()
    private let check: StubCheckMusicAuthorizationUseCase
    private let accountName: StubFetchMusicAccountNameUseCase
    private let disconnect: StubDisconnectMusicUseCase
    private var router: (any ViewableRouting)?

    private var view: FakeSettingsView { views.views[0] }

    init() {
        check = StubCheckMusicAuthorizationUseCase(isAuthorized: false)
        accountName = StubFetchMusicAccountNameUseCase(result: .success("carti"))
        disconnect = StubDisconnectMusicUseCase(check: check)
    }

    private func build(isAuthorized: Bool = false, loginSucceeds: Bool = true) {
        check.isAuthorized = isAuthorized
        let dependency = FakeSettingsDependency(
            fetchSelectedMusicAppUseCase: FetchSelectedMusicAppUseCaseImpl(preference: preference),
            saveSelectedMusicAppUseCase: SaveSelectedMusicAppUseCaseImpl(preference: preference),
            fetchAppearanceModeUseCase: FetchAppearanceModeUseCaseImpl(preference: appearance),
            saveAppearanceModeUseCase: SaveAppearanceModeUseCaseImpl(preference: appearance),
            checkMusicAuthorizationUseCase: check,
            authorizeMusicUseCase: StubAuthorizeMusicUseCase(check: check, succeeds: loginSucceeds),
            disconnectMusicUseCase: disconnect,
            fetchMusicAccountNameUseCase: accountName
        )
        let router = SettingsBuilder(dependency: dependency, viewFactory: views).build(listener: listener)
        parent.attach(router)
        self.router = router
    }

    @Test func 계정이연결돼있을때_화면이나타나면_고른앱과닉네임을그리는지() async {
        // given
        build(isAuthorized: true)

        // when
        view.onAction?(.appeared)
        await runCurrent()

        // then
        #expect(view.state == SettingsViewState(selectedApp: .appleMusic, account: .connected(name: "carti")))
    }

    @Test func 닉네임조회가실패할때_화면이나타나면_닉네임없이연결됨을그리는지() async {
        // given
        accountName.result = .failure(StubAccountNameError())
        build(isAuthorized: true)

        // when
        view.onAction?(.appeared)
        await runCurrent()

        // then
        #expect(view.state?.account == .connected(name: nil))
    }

    @Test func 닉네임이비어있을때_화면이나타나면_닉네임없이연결됨을그리는지() async {
        // given
        accountName.result = .success("  ")
        build(isAuthorized: true)

        // when
        view.onAction?(.appeared)
        await runCurrent()

        // then
        #expect(view.state?.account == .connected(name: nil))
    }

    @Test func 계정이없을때_화면이나타나면_미연결을그리는지() async {
        // given
        build(isAuthorized: false)

        // when
        view.onAction?(.appeared)
        await runCurrent()

        // then
        #expect(view.state == SettingsViewState(selectedApp: .appleMusic, account: .disconnected))
    }

    @Test func 스포티파이를골랐고계정이없을때_화면이나타나면_기본값과같아도한번은그리는지() async {
        // given
        preference.select(.spotify)
        build(isAuthorized: false)

        // when
        view.onAction?(.appeared)
        await runCurrent()

        // then
        #expect(view.state == SettingsViewState(selectedApp: .spotify, account: .disconnected))
    }

    @Test func 화면을그린뒤_음악앱을고르면_기기에저장하고고른앱을그리는지() async {
        // given
        build()
        view.onAction?(.appeared)
        await runCurrent()

        // when
        view.onAction?(.musicAppSelected(.spotify))
        await runCurrent()

        // then
        #expect(preference.selectedApp == .spotify)
        #expect(view.state?.selectedApp == .spotify)
    }

    @Test func 미연결일때_연결을누르면_로그인하고연결됨과닉네임을그리는지() async {
        // given
        build(isAuthorized: false)
        view.onAction?(.appeared)
        await runCurrent()

        // when
        view.onAction?(.connectTapped)
        await runCurrent()

        // then
        #expect(view.states.map(\.account).contains(.connecting))
        #expect(view.state?.account == .connected(name: "carti"))
    }

    @Test func 로그인이실패할때_연결을누르면_미연결로돌아가는지() async {
        // given
        build(isAuthorized: false, loginSucceeds: false)
        view.onAction?(.appeared)
        await runCurrent()

        // when
        view.onAction?(.connectTapped)
        await runCurrent()

        // then
        #expect(view.state?.account == .disconnected)
    }

    @Test func 연결됐을때_해제를누르면_확인없이바로토큰을지우고미연결을그리는지() async {
        // given
        build(isAuthorized: true)
        view.onAction?(.appeared)
        await runCurrent()

        // when
        view.onAction?(.disconnectTapped)

        // then
        #expect(disconnect.callCount == 1)
        #expect(view.state?.account == .disconnected)
    }

    @Test func 내체크리스트를누르면_리스너에알리는지() async {
        // given
        build(isAuthorized: false)
        view.onAction?(.appeared)
        await runCurrent()

        // when
        view.onAction?(.checklistTapped)

        // then
        #expect(listener.checklistTapCount == 1)
    }

    @Test func 다크모드가저장돼있을때_화면이나타나면_다크를그리는지() async {
        // given
        appearance.mode = .dark
        build()

        // when
        view.onAction?(.appeared)
        await runCurrent()

        // then
        #expect(view.state?.appearanceMode == .dark)
    }

    @Test func 화면이보일때_라이트를고르면_저장하고라이트를그리는지() async {
        // given
        build()
        view.onAction?(.appeared)
        await runCurrent()

        // when
        view.onAction?(.appearanceSelected(.light))
        await runCurrent()

        // then
        #expect(appearance.mode == .light)
        #expect(view.state?.appearanceMode == .light)
    }
}

