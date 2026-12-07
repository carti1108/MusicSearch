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
}
