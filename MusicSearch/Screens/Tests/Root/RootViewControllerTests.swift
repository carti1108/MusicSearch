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
    func didPopBySystem() { systemBackCount += 1 }
}

@MainActor
private final class BackAwareScreen: UIKitViewControllable {
    let controller = BackAwareController()
    var uiviewController: UIViewController { controller }
}

/// iOS 셸: 탭 2개, 아카이브 탭 쌓기, 모달(#43, 결정 1).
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
        #expect(root.archiveNavigation.viewControllers == [archive.uiviewController])
        #expect(root.viewControllers?.count == 2)
        #expect(root.viewControllers?.last === map.uiviewController)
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
        #expect(root.viewControllers?[1] === map.uiviewController)
        #expect(root.viewControllers?.last === settings.uiviewController)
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
        root.show(folder, in: .stack)

        // then
        #expect(root.archiveNavigation.viewControllers == [archive.uiviewController, folder.uiviewController])
    }

    @Test func 쌓인화면이있을때_숨기면_그화면부터빼는지() {
        // given
        let archive = TestScreen()
        let folder = TestScreen()
        let detail = TestScreen()
        root.show(archive, in: .tab(.archive))
        root.show(folder, in: .stack)
        root.show(detail, in: .stack)

        // when
        root.hide(folder)

        // then
        #expect(root.archiveNavigation.viewControllers == [archive.uiviewController])
    }

    @Test func 쌓인화면이있을때_시스템뒤로가기로빠지면_그화면에뒤로를알리는지() {
        // given
        let archive = TestScreen()
        let search = BackAwareScreen()
        root.show(archive, in: .tab(.archive))
        root.show(search, in: .stack)

        // when
        root.archiveNavigation.popViewController(animated: false)
        root.navigationController(root.archiveNavigation, didShow: archive.uiviewController, animated: false)

        // then
        #expect(search.controller.systemBackCount == 1)
    }

    @Test func 쌓인화면이있을때_코드로숨기면_뒤로를알리지않는지() {
        // given
        let archive = TestScreen()
        let search = BackAwareScreen()
        root.show(archive, in: .tab(.archive))
        root.show(search, in: .stack)

        // when
        root.hide(search)
        root.navigationController(root.archiveNavigation, didShow: archive.uiviewController, animated: false)

        // then
        #expect(search.controller.systemBackCount == 0)
    }

    @Test func 쌓인화면이있을때_뒤로가기제스처를_시작할수있는지() throws {
        // given
        root.show(TestScreen(), in: .tab(.archive))
        root.show(TestScreen(), in: .stack)
        let gesture = try #require(root.archiveNavigation.interactivePopGestureRecognizer)

        // when / then
        #expect(gesture.isEnabled)
        #expect(root.gestureRecognizerShouldBegin(gesture))
    }

    @Test func 아카이브탭첫화면만있을때_뒤로가기제스처를_시작하지않는지() throws {
        // given
        root.show(TestScreen(), in: .tab(.archive))
        let gesture = try #require(root.archiveNavigation.interactivePopGestureRecognizer)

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

    // MARK: - 지도에서 새로 디깅(MAP-002-F). 앱처럼 전환을 켜고 본다.

    /// 화면 하나를 쌓아 둔 채 지도 탭으로 옮긴 셸.
    private func animatedRootOnMap(stacking screen: any UIKitViewControllable) async -> (root: RootViewController, home: TestScreen) {
        let animatedRoot = RootViewController(modalPresenter: presenter)
        window.rootViewController = animatedRoot
        let home = TestScreen()
        animatedRoot.show(home, in: .tab(.archive))
        animatedRoot.show(TestScreen(), in: .tab(.genreMap))
        animatedRoot.show(screen, in: .stack)
        await settle(animatedRoot)
        animatedRoot.select(.genreMap)
        await settle(animatedRoot)
        return (animatedRoot, home)
    }

    /// 쌓기 전환이 끝나고 `didShow`까지 불릴 때까지 기다린다.
    private func settle(_ root: RootViewController) async {
        try? await Task.sleep(for: .milliseconds(100))
        while root.archiveNavigation.transitionCoordinator != nil { try? await Task.sleep(for: .milliseconds(20)) }
        try? await Task.sleep(for: .milliseconds(100))
    }

    @Test func 화면이쌓인채지도탭일때_그화면을빼고아카이브탭에새화면을쌓으면_새화면만남고뒤로를알리지않는지() async {
        // given
        let old = BackAwareScreen()
        let new = BackAwareScreen()
        let (root, home) = await animatedRootOnMap(stacking: old)

        // when
        root.hide(old)
        root.select(.archive)
        root.show(new, in: .stack)
        await settle(root)

        // then
        #expect(root.archiveNavigation.viewControllers == [home.uiviewController, new.controller])
        #expect(root.archiveNavigation.visibleViewController === new.controller)
        #expect(old.controller.systemBackCount == 0)
        #expect(new.controller.systemBackCount == 0)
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
        #expect(root.archiveNavigation.viewControllers == [home.uiviewController])
        #expect(screen.controller.systemBackCount == 0)
    }
}
