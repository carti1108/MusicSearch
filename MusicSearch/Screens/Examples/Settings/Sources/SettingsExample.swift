import IOSScreens
import RIBs
import RIBsUIKit
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureSettings
import SharedFeatureSettingsInterface
import SharedFeatureSettingsTesting
import SharedPresentationTesting
import UIKit

@MainActor
func makeExampleRootViewController() -> UIViewController {
    SettingsExample().makeRoot()
}

/// 설정 탭 화면만 띄운다. 메뉴로 돌아오도록 시스템 내비게이션 바를 쓴다. Spotify 로그인과 닉네임은 대역이다.
@MainActor
final class SettingsExample: NSObject, SettingsListener, UINavigationControllerDelegate {
    private let parent = TestParentRouter()
    private let preference = StubMusicAppPreference()
    private let appearance = StubAppearancePreference()
    private var settings: (any ViewableRouting)?
    private weak var navigation: UINavigationController?
    private weak var menu: ExampleMenuViewController?

    func makeRoot() -> UIViewController {
        let menu = ExampleMenuViewController(title: "설정", items: [
            .init(title: "설정 열기 · 미연결") { self.open(isConnected: false) },
            .init(title: "설정 열기 · 연결됨(닉네임)") { self.open(isConnected: true) },
            .init(title: "설정 열기 · 닉네임 조회 실패") { self.open(isConnected: true, name: .failure(StubAccountNameError())) },
            .init(title: "설정 열기 · 로그인 실패") { self.open(isConnected: false, loginSucceeds: false) },
        ])
        let navigation = UINavigationController(rootViewController: menu)
        navigation.delegate = self
        self.menu = menu
        self.navigation = navigation
        return navigation
    }

    /// 시스템 뒤로로 메뉴에 돌아오면 설정 RIB을 뗀다.
    func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) {
        guard let settings, !navigationController.viewControllers.contains(settings.viewControllable.uiviewController) else { return }
        self.settings = nil
        parent.detach(settings)
        menu?.log("뒤로 · 고른 앱 \(preference.selectedApp.apiValue)")
    }

    func didTapMyChecklist() {
        menu?.log("내 체크리스트 누름 (앱에서는 시트로 열림)")
    }

    private func open(
        isConnected: Bool,
        name: Result<String?, StubAccountNameError> = .success("carti"),
        loginSucceeds: Bool = true
    ) {
        guard settings == nil, let navigation else { return }
        let check = StubCheckMusicAuthorizationUseCase(isAuthorized: isConnected)
        let dependency = FakeSettingsDependency(
            fetchSelectedMusicAppUseCase: FetchSelectedMusicAppUseCaseImpl(preference: preference),
            saveSelectedMusicAppUseCase: SaveSelectedMusicAppUseCaseImpl(preference: preference),
            fetchAppearanceModeUseCase: FetchAppearanceModeUseCaseImpl(preference: appearance),
            saveAppearanceModeUseCase: SaveAppearanceModeUseCaseImpl(preference: appearance),
            checkMusicAuthorizationUseCase: check,
            authorizeMusicUseCase: StubAuthorizeMusicUseCase(check: check, succeeds: loginSucceeds),
            disconnectMusicUseCase: StubDisconnectMusicUseCase(check: check),
            fetchMusicAccountNameUseCase: StubFetchMusicAccountNameUseCase(result: name)
        )
        let router = SettingsBuilder(dependency: dependency, viewFactory: IOSViewFactory()).build(listener: self)
        parent.attach(router)
        navigation.pushViewController(router.viewControllable.uiviewController, animated: true)
        settings = router
    }
}
