import RIBs
import RIBsUIKit
import SharedAppRoot
import UIKit

/// iOS 셸(결정 1): 아카이브 · 지도 탭, 아카이브 탭 위 쌓기, 모달.
/// 뒤로 가기·닫기는 각 화면의 버튼이 Shared에 알리고 Shared가 `hide`를 부른다. 그래서 시스템 뒤로 가기 제스처는 끈다.
@MainActor
public final class RootViewController: UITabBarController, RootViewControllable, UIKitViewControllable {
    public let archiveNavigation = UINavigationController()
    private var genreMapController: UIViewController?
    private var modalControllers: [UIViewController] = []
    private let animated: Bool
    private let modalPresenter: any ModalPresenting

    /// `animated`는 테스트가 쌓기 전환을 바로 끝내려고 끈다.
    public init(animated: Bool = true, modalPresenter: any ModalPresenting = UIKitModalPresenter()) {
        self.animated = animated
        self.modalPresenter = modalPresenter
        super.init(nibName: nil, bundle: nil)
        archiveNavigation.tabBarItem = UITabBarItem(title: "아카이브", image: UIImage(systemName: "square.stack.fill"), tag: 0)
        archiveNavigation.setNavigationBarHidden(true, animated: false)
        archiveNavigation.interactivePopGestureRecognizer?.isEnabled = false
        tabBar.tintColor = UIColor(red: 0x7D / 255, green: 0xDE / 255, blue: 0xF5 / 255, alpha: 1)
        overrideUserInterfaceStyle = .dark
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    public func show(_ child: any ViewControllable, in slot: RootSlot) {
        let controller = child.uiviewController
        switch slot {
        case .tab(.archive):
            archiveNavigation.setViewControllers([controller], animated: false)
            updateTabs()
        case .tab(.genreMap):
            controller.tabBarItem = UITabBarItem(title: "지도", image: UIImage(systemName: "map.fill"), tag: 1)
            genreMapController = controller
            updateTabs()
        case .stack:
            archiveNavigation.pushViewController(controller, animated: animated)
        case .modal:
            // HIG Sheets: 손잡이로 시트임을 보이고 쓸어내려 닫게 둔다. 닫기를 막을지는 각 화면이 정한다(ARC-020).
            controller.sheetPresentationController?.prefersGrabberVisible = true
            modalControllers.append(controller)
            modalPresenter.present(controller, from: topPresenter)
        }
    }

    public func hide(_ child: any ViewControllable) {
        let controller = child.uiviewController
        if let index = modalControllers.firstIndex(of: controller) {
            modalControllers.remove(at: index)
            modalPresenter.dismiss(controller)
        } else if let index = archiveNavigation.viewControllers.firstIndex(of: controller), index > 0 {
            archiveNavigation.setViewControllers(Array(archiveNavigation.viewControllers[..<index]), animated: animated)
        } else if controller === genreMapController {
            genreMapController = nil
            updateTabs()
        }
    }

    public func select(_ tab: RootTab) {
        selectedIndex = tab == .archive ? 0 : 1
    }

    private func updateTabs() {
        setViewControllers([archiveNavigation] + (genreMapController.map { [$0] } ?? []), animated: false)
    }

    /// 이미 띄운 모달이 있으면 그 위에 띄운다.
    private var topPresenter: UIViewController {
        var presenter: UIViewController = self
        while let presented = presenter.presentedViewController {
            presenter = presented
        }
        return presenter
    }
}
