import IOSScreens
import RIBs
import RIBsUIKit
import SharedAppRoot
import Testing
import UIKit

/// 화면 자리 하나. 뷰 컨트롤러만 있으면 된다.
@MainActor
private final class TestScreen: UIKitViewControllable {
    let uiviewController = UIViewController()
}

/// 시스템 뒤로 가기를 알림받는 화면.
@MainActor
private final class BackAwareController: UIViewController, SystemBackHandling {
    private(set) var systemBackCount = 0
    var onSystemBack: (() -> Void)?
    func didPopBySystem() {
        systemBackCount += 1
        onSystemBack?()
    }
}

@MainActor
private final class BackAwareScreen: UIKitViewControllable {
    let controller = BackAwareController()
    var uiviewController: UIViewController { controller }
}

/// iOS 셸: 네 탭, 탭마다 따로 쌓기, 모달(#43, 결정 1).
@MainActor
final class RootViewControllerTests {
    private let presenter = SpyModalPresenter()
    private let root: RootViewController
    private let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))

    init() {
        root = RootViewController(animated: false, modalPresenter: presenter)
        window.rootViewController = root
        window.makeKeyAndVisible()
    }

    @Test func 탭화면이붙었을때_탭은_아카이브와지도순서인지() {
        // given
        let archive = TestScreen()
        let map = TestScreen()

        // when
        root.show(map, in: .tab(.genreMap))
        root.show(archive, in: .tab(.archive))

        // then
        #expect(root.navigation(for: .archive).viewControllers == [archive.uiviewController])
        #expect(root.viewControllers?.count == 2)
        #expect(root.viewControllers?.last === root.navigation(for: .genreMap))
        #expect(root.navigation(for: .genreMap).viewControllers == [map.uiviewController])
    }

    @Test func 세탭화면이붙었을때_탭은_아카이브와지도와설정순서인지() {
        // given
        let map = TestScreen()
        let settings = TestScreen()

        // when
        root.show(settings, in: .tab(.settings))
        root.show(TestScreen(), in: .tab(.archive))
        root.show(map, in: .tab(.genreMap))

        // then
        #expect(root.viewControllers?.count == 3)
        #expect(root.viewControllers?[1] === root.navigation(for: .genreMap))
        #expect(root.navigation(for: .genreMap).viewControllers == [map.uiviewController])
        #expect(root.viewControllers?.last === root.navigation(for: .settings))
        #expect(root.navigation(for: .settings).viewControllers == [settings.uiviewController])
    }

    @Test func 세탭이붙어있을때_설정을고르면_설정탭이선택되는지() {
        // given
        root.show(TestScreen(), in: .tab(.archive))
        root.show(TestScreen(), in: .tab(.genreMap))
        root.show(TestScreen(), in: .tab(.settings))

        // when
        root.select(.settings)

        // then
        #expect(root.selectedIndex == 2)
    }

    @Test func 탭이붙어있을때_지도를고르면_지도탭이선택되는지() {
        // given
        root.show(TestScreen(), in: .tab(.archive))
        root.show(TestScreen(), in: .tab(.genreMap))

        // when
        root.select(.genreMap)

        // then
        #expect(root.selectedIndex == 1)
    }

    @Test func 아카이브탭이있을때_쌓기자리에보이면_아카이브내비게이션에쌓는지() {
        // given
        let archive = TestScreen()
        let folder = TestScreen()
        root.show(archive, in: .tab(.archive))

        // when
        root.show(folder, in: .stack(.archive))

        // then
        #expect(root.navigation(for: .archive).viewControllers == [archive.uiviewController, folder.uiviewController])
    }

    @Test func 쌓인화면이있을때_숨기면_그화면부터빼는지() {
        // given
        let archive = TestScreen()
        let folder = TestScreen()
        let detail = TestScreen()
        root.show(archive, in: .tab(.archive))
        root.show(folder, in: .stack(.archive))
        root.show(detail, in: .stack(.archive))

        // when
        root.hide(folder)

        // then
        #expect(root.navigation(for: .archive).viewControllers == [archive.uiviewController])
    }

    @Test func 쌓인화면이있을때_시스템뒤로가기로빠지면_그화면에뒤로를알리는지() {
        // given
        let archive = TestScreen()
        let search = BackAwareScreen()
        root.show(archive, in: .tab(.archive))
        root.show(search, in: .stack(.archive))

        // when
        root.navigation(for: .archive).popViewController(animated: false)
        root.navigationController(root.navigation(for: .archive), didShow: archive.uiviewController, animated: false)

        // then
        #expect(search.controller.systemBackCount == 1)
    }

    @Test func 쌓인화면이있을때_코드로숨기면_뒤로를알리지않는지() {
        // given
        let archive = TestScreen()
        let search = BackAwareScreen()
        root.show(archive, in: .tab(.archive))
        root.show(search, in: .stack(.archive))

        // when
        root.hide(search)
        root.navigationController(root.navigation(for: .archive), didShow: archive.uiviewController, animated: false)

        // then
        #expect(search.controller.systemBackCount == 0)
    }

    @Test func 쌓인화면이있을때_뒤로가기제스처를_시작할수있는지() throws {
        // given
        root.show(TestScreen(), in: .tab(.archive))
        root.show(TestScreen(), in: .stack(.archive))
        let gesture = try #require(root.navigation(for: .archive).interactivePopGestureRecognizer)

        // when / then
        #expect(gesture.isEnabled)
        #expect(root.gestureRecognizerShouldBegin(gesture))
    }

    @Test func 아카이브탭첫화면만있을때_뒤로가기제스처를_시작하지않는지() throws {
        // given
        root.show(TestScreen(), in: .tab(.archive))
        let gesture = try #require(root.navigation(for: .archive).interactivePopGestureRecognizer)

        // when / then
        #expect(!root.gestureRecognizerShouldBegin(gesture))
    }

    @Test func 탭이있을때_모달자리에보이면_손잡이가있는시트로탭컨트롤러위에띄우는지() {
        // given
        let editor = TestScreen()
        root.show(TestScreen(), in: .tab(.archive))

        // when
        root.show(editor, in: .modal)

        // then
        #expect(presenter.presented.map(\.controller) == [editor.uiviewController])
        #expect(presenter.presented.first?.presenter === root)
        #expect(editor.uiviewController.sheetPresentationController?.prefersGrabberVisible == true)
        #expect(editor.uiviewController.isModalInPresentation == false)
    }

    @Test func 모달이떠있을때_숨기면_그화면을닫는지() {
        // given
        let editor = TestScreen()
        root.show(editor, in: .modal)

        // when
        root.hide(editor)

        // then
        #expect(presenter.dismissed == [editor.uiviewController])
    }

    @Test func 지도탭위에시트가떠있을때_아카이브탭을고르면_시트를한꺼번에닫는지() {
        // given
        root.show(TestScreen(), in: .tab(.archive))
        root.show(TestScreen(), in: .tab(.genreMap))
        root.select(.genreMap)
        let countBefore = presenter.dismissAllPresenters.count

        // when
        root.select(.archive)

        // then
        #expect(presenter.dismissAllPresenters.count == countBefore + 1)
        #expect(presenter.dismissAllPresenters.last === root)
    }

    @Test func 이미아카이브탭일때_아카이브탭을고르면_시트를그대로두는지() {
        // given
        root.show(TestScreen(), in: .tab(.archive))

        // when
        root.select(.archive)

        // then
        #expect(presenter.dismissAllPresenters.isEmpty)
    }

    @Test func 탭이붙어있을때_사용자가탭바로옮기면_보이는탭을알려주는지() {
        // given
        root.show(TestScreen(), in: .tab(.archive))
        root.show(TestScreen(), in: .tab(.genreMap))
        root.show(TestScreen(), in: .tab(.stats))
        root.show(TestScreen(), in: .tab(.settings))

        // when
        let tabs = (0..<4).map { index in
            root.selectedIndex = index
            return root.visibleTab
        }

        // then
        #expect(tabs == [.archive, .genreMap, .stats, .settings])
    }

    // MARK: - 탭마다 따로 쌓기

    private func attachAllTabs(to root: RootViewController) {
        for tab in RootTab.allCases { root.show(TestScreen(), in: .tab(tab)) }
    }

    @Test(arguments: RootTab.allCases)
    func 네탭이붙어있을때_한탭에화면을쌓으면_그탭스택에만쌓이는지(tab: RootTab) {
        // given
        attachAllTabs(to: root)
        let screen = TestScreen()

        // when
        root.show(screen, in: .stack(tab))

        // then
        let stacked = RootTab.allCases.filter { root.navigation(for: $0).viewControllers.count > 1 }
        #expect(stacked == [tab])
        #expect(root.navigation(for: tab).topViewController === screen.uiviewController)
        #expect(root.navigation(for: tab).isNavigationBarHidden)
    }

    @Test(arguments: RootTab.allCases)
    func 네탭에화면이쌓였을때_한화면을숨기면_그탭에서만빠지는지(tab: RootTab) {
        // given
        attachAllTabs(to: root)
        let screens = Dictionary(uniqueKeysWithValues: RootTab.allCases.map { ($0, TestScreen()) })
        for (tab, screen) in screens { root.show(screen, in: .stack(tab)) }

        // when
        if let screen = screens[tab] { root.hide(screen) }

        // then
        let emptied = RootTab.allCases.filter { root.navigation(for: $0).viewControllers.count == 1 }
        #expect(emptied == [tab])
    }

    @Test(arguments: RootTab.allCases)
    func 네탭에화면이쌓였을때_한탭에서시스템뒤로가기로빠지면_그탭화면에만뒤로를알리는지(tab: RootTab) throws {
        // given
        attachAllTabs(to: root)
        let screens = Dictionary(uniqueKeysWithValues: RootTab.allCases.map { ($0, BackAwareScreen()) })
        for (tab, screen) in screens { root.show(screen, in: .stack(tab)) }
        let navigation = root.navigation(for: tab)
        let home = try #require(navigation.viewControllers.first)

        // when
        navigation.popViewController(animated: false)
        root.navigationController(navigation, didShow: home, animated: false)

        // then
        let notified = RootTab.allCases.filter { screens[$0]?.controller.systemBackCount == 1 }
        #expect(notified == [tab])
    }

    @Test func 한탭에화면이두개쌓였을때_첫화면으로한번에돌아가면_위화면부터한번씩뒤로를알리는지() throws {
        // given
        attachAllTabs(to: root)
        let lower = BackAwareScreen()
        let upper = BackAwareScreen()
        var notified: [UIViewController] = []
        for screen in [lower, upper] {
            screen.controller.onSystemBack = { notified.append(screen.controller) }
            root.show(screen, in: .stack(.stats))
        }
        let navigation = root.navigation(for: .stats)
        let home = try #require(navigation.viewControllers.first)

        // when
        navigation.popToRootViewController(animated: false)
        root.navigationController(navigation, didShow: home, animated: false)

        // then
        #expect(notified == [upper.controller, lower.controller])
    }

    @Test(arguments: RootTab.allCases)
    func 한탭에만화면이쌓였을때_뒤로가기제스처를_그탭에서만시작하는지(tab: RootTab) throws {
        // given
        attachAllTabs(to: root)
        root.show(TestScreen(), in: .stack(tab))

        // when / then
        let started = try RootTab.allCases.filter {
            let gesture = try #require(root.navigation(for: $0).interactivePopGestureRecognizer)
            return gesture.delegate === root && root.gestureRecognizerShouldBegin(gesture)
        }
        #expect(started == [tab])
    }

    @Test func 지도탭위에시트가떠있을때_시트를모두닫으면_탭을옮기지않고한꺼번에닫는지() {
        // given
        attachAllTabs(to: root)
        root.select(.genreMap)
        let countBefore = presenter.dismissAllPresenters.count

        // when
        root.dismissSheets()

        // then
        #expect(presenter.dismissAllPresenters.count == countBefore + 1)
        #expect(presenter.dismissAllPresenters.last === root)
        #expect(root.visibleTab == .genreMap)
    }

    // MARK: - 새로 디깅(MAP-002-F). 앱처럼 전환을 켜고 본다.

    /// 화면 하나를 쌓아 둔 채 지도 탭으로 옮긴 셸.
    private func animatedRootOnMap(stacking screen: any UIKitViewControllable) async -> (root: RootViewController, home: TestScreen) {
        let animatedRoot = RootViewController(modalPresenter: presenter)
        window.rootViewController = animatedRoot
        let home = TestScreen()
        animatedRoot.show(home, in: .tab(.archive))
        animatedRoot.show(TestScreen(), in: .tab(.genreMap))
        animatedRoot.show(screen, in: .stack(.archive))
        await settle(animatedRoot)
        animatedRoot.select(.genreMap)
        await settle(animatedRoot)
        return (animatedRoot, home)
    }

    /// 쌓기 전환이 끝나고 `didShow`까지 불릴 때까지 기다린다.
    private func settle(_ root: RootViewController) async {
        try? await Task.sleep(for: .milliseconds(100))
        while RootTab.allCases.contains(where: { root.navigation(for: $0).transitionCoordinator != nil }) { try? await Task.sleep(for: .milliseconds(20)) }
        try? await Task.sleep(for: .milliseconds(100))
    }

    @Test func 아카이브탭에화면이쌓인채지도탭일때_그화면을빼고지도탭에새화면을쌓으면_새화면만남고뒤로를알리지않는지() async {
        // given
        let old = BackAwareScreen()
        let new = BackAwareScreen()
        let (root, home) = await animatedRootOnMap(stacking: old)

        // when
        root.hide(old)
        root.show(new, in: .stack(.genreMap))
        await settle(root)

        // then
        #expect(root.visibleTab == .genreMap)
        #expect(root.navigation(for: .archive).viewControllers == [home.uiviewController])
        #expect(root.navigation(for: .genreMap).visibleViewController === new.controller)
        #expect(old.controller.systemBackCount == 0)
        #expect(new.controller.systemBackCount == 0)
    }

    @Test func 보이는탭에화면이두개쌓였을때_아래화면을새화면으로바꾸면_새화면만남고뒤로를알리지않는지() async {
        // given
        let lower = BackAwareScreen()
        let upper = BackAwareScreen()
        let new = BackAwareScreen()
        let (root, _) = await animatedRootOnMap(stacking: BackAwareScreen())
        root.show(lower, in: .stack(.genreMap))
        await settle(root)
        root.show(upper, in: .stack(.genreMap))
        await settle(root)
        let navigation = root.navigation(for: .genreMap)

        // when
        root.replace(lower, with: new, in: .genreMap)
        await settle(root)

        // then
        #expect(navigation.viewControllers.count == 2)
        #expect(navigation.visibleViewController === new.controller)
        #expect(new.controller.viewIfLoaded?.window != nil)
        #expect([lower, upper, new].map(\.controller.systemBackCount) == [0, 0, 0])
    }

    @Test func 시스템뒤로가기로빠진뒤_같은탭에다시쌓고코드로빼면_뒤로를한번만알리는지() async {
        // given
        let swiped = BackAwareScreen()
        let next = BackAwareScreen()
        let (root, _) = await animatedRootOnMap(stacking: BackAwareScreen())
        root.show(swiped, in: .stack(.genreMap))
        await settle(root)
        root.navigation(for: .genreMap).popViewController(animated: true)
        await settle(root)

        // when
        root.show(next, in: .stack(.genreMap))
        await settle(root)
        root.hide(next)
        await settle(root)

        // then
        #expect(swiped.controller.systemBackCount == 1)
        #expect(next.controller.systemBackCount == 0)
    }

    /// Shared는 새 화면을 쌓은 뒤 목록에 넣는다. 빠진 화면을 그 전에 알려야 Shared가 새 화면을 떼지 않는다.
    @Test(arguments: [false, true])
    func 시스템뒤로가기전환이끝나기전일때_같은탭에새화면을보이면_쌓기전에빠진화면을알리는지(replacing: Bool) async {
        // given
        let swiped = BackAwareScreen()
        let next = BackAwareScreen()
        let (root, _) = await animatedRootOnMap(stacking: BackAwareScreen())
        root.show(swiped, in: .stack(.genreMap))
        await settle(root)
        let navigation = root.navigation(for: .genreMap)
        var stackedNextWhenNotified: Bool?
        swiped.controller.onSystemBack = { stackedNextWhenNotified = navigation.viewControllers.contains(next.controller) }
        navigation.popViewController(animated: true)

        // when
        if replacing {
            root.replace(swiped, with: next, in: .genreMap)
        } else {
            root.show(next, in: .stack(.genreMap))
        }
        await settle(root)

        // then
        #expect(stackedNextWhenNotified == false)
        #expect(navigation.topViewController === next.controller)
        #expect([swiped, next].map(\.controller.systemBackCount) == [1, 0])
    }

    @Test func 코드로뺀전환이끝나기전일때_같은탭에새화면을쌓으면_새화면이남고뒤로를알리지않는지() async {
        // given
        let old = BackAwareScreen()
        let next = BackAwareScreen()
        let (root, _) = await animatedRootOnMap(stacking: BackAwareScreen())
        root.show(old, in: .stack(.genreMap))
        await settle(root)
        root.hide(old)
        try? await Task.sleep(for: .milliseconds(50))

        // when
        root.show(next, in: .stack(.genreMap))
        await settle(root)

        // then
        #expect(root.navigation(for: .genreMap).topViewController === next.controller)
        #expect([old, next].map(\.controller.systemBackCount) == [0, 0])
    }

    @Test func 새화면을쌓은채아카이브탭일때_지도탭으로옮기고빼면_첫화면만남고뒤로를알리지않는지() async {
        // given
        let screen = BackAwareScreen()
        let (root, home) = await animatedRootOnMap(stacking: screen)
        root.select(.archive)
        await settle(root)

        // when
        root.select(.genreMap)
        root.hide(screen)
        await settle(root)

        // then
        #expect(root.visibleTab == .genreMap)
        #expect(root.navigation(for: .archive).viewControllers == [home.uiviewController])
        #expect(screen.controller.systemBackCount == 0)
    }
}
