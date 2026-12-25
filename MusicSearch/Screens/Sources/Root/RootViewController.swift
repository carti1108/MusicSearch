import MSDesignSystem
import RIBs
import RIBsUIKit
import SharedAppRoot
import UIKit

/// iOS 셸(결정 1): 아카이브 · 지도 탭, 아카이브 탭 위 쌓기, 모달.
/// 뒤로 가기·닫기는 각 화면의 버튼이 Shared에 알리고 Shared가 `hide`를 부른다.
/// 가장자리 쓸기로 화면이 빠지면 그 화면(`SystemBackHandling`)에 알려 뒤로 버튼과 같은 동작을 Shared에 보내게 한다.
@MainActor
public final class RootViewController: UITabBarController, RootViewControllable, UIKitViewControllable,
    UINavigationControllerDelegate, UIGestureRecognizerDelegate {
    public let archiveNavigation = UINavigationController()
    /// Shared가 알고 있는 쌓기 순서. 시스템이 뺀 화면을 찾는 데 쓴다.
    private var knownStack: [UIViewController] = []
    private var genreMapController: UIViewController?
    private var statsController: UIViewController?
    private var settingsController: UIViewController?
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
        archiveNavigation.delegate = self
        // 내비게이션 바를 숨기면 시스템 뒤로 제스처가 멈추므로 대리자를 직접 둔다.
        archiveNavigation.interactivePopGestureRecognizer?.delegate = self
        archiveNavigation.interactivePopGestureRecognizer?.isEnabled = true
        tabBar.tintColor = DSColor.tabBarSelected.uiColor
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    public func show(_ child: any ViewControllable, in slot: RootSlot) {
        let controller = child.uiviewController
        switch slot {
        case .tab(.archive):
            knownStack = [controller]
            archiveNavigation.setViewControllers([controller], animated: false)
            updateTabs()
        case .tab(.genreMap):
            controller.tabBarItem = UITabBarItem(title: "지도", image: UIImage(systemName: "map.fill"), tag: 1)
            genreMapController = controller
            updateTabs()
        case .tab(.stats):
            controller.tabBarItem = UITabBarItem(title: "통계", image: UIImage(systemName: "chart.bar.fill"), tag: 2)
            statsController = controller
            updateTabs()
        case .tab(.settings):
            controller.tabBarItem = UITabBarItem(title: "설정", image: UIImage(systemName: "gearshape.fill"), tag: 3)
            settingsController = controller
            updateTabs()
        case .stack:
            knownStack.append(controller)
            archiveNavigation.pushViewController(controller, animated: animated)
        case .modal:
            // HIG Sheets: 손잡이로 시트임을 보이고 쓸어내려 닫게 둔다. 닫기를 막을지는 각 화면이 정한다(ARC-020).
            controller.sheetPresentationController?.prefersGrabberVisible = true
            modalControllers.append(controller)
            // 검색창 커서가 남아 있으면 시트가 닫힐 때 키보드가 다시 열린다. 띄우기 전에 내린다.
            topPresenter.view.endEditing(true)
            modalPresenter.present(controller, from: topPresenter)
        }
    }

    public func hide(_ child: any ViewControllable) {
        let controller = child.uiviewController
        if let index = modalControllers.firstIndex(of: controller) {
            modalControllers.remove(at: index)
            modalPresenter.dismiss(controller)
        } else if let index = archiveNavigation.viewControllers.firstIndex(of: controller), index > 0 {
            let remaining = Array(archiveNavigation.viewControllers[..<index])
            knownStack = remaining
            archiveNavigation.setViewControllers(remaining, animated: animated)
        } else if controller === genreMapController {
            genreMapController = nil
            updateTabs()
        } else if controller === statsController {
            statsController = nil
            updateTabs()
        } else if controller === settingsController {
            settingsController = nil
            updateTabs()
        }
    }

    /// 화면 전환이 끝났을 때, Shared가 모르는 사이 빠진 화면(가장자리 쓸기)에 뒤로를 알린다. 위 화면부터 알린다.
    public func navigationController(
        _ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool
    ) {
        let current = navigationController.viewControllers
        let popped = knownStack.filter { !current.contains($0) }
        knownStack = current
        for controller in popped.reversed() {
            (controller as? any SystemBackHandling)?.didPopBySystem()
        }
    }

    /// 첫 화면에서는 뒤로 제스처를 시작하지 않는다.
    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        archiveNavigation.viewControllers.count > 1
    }

    public var visibleTab: RootTab {
        switch selectedViewController {
        case let controller? where controller === genreMapController: .genreMap
        case let controller? where controller === statsController: .stats
        case let controller? where controller === settingsController: .settings
        default: .archive
        }
    }

    /// 다른 탭으로 옮기면 지금 탭 위에 뜬 시트가 새 탭을 가리지 않게 모두 닫는다.
    public func select(_ tab: RootTab) {
        let target: UIViewController? = switch tab {
        case .archive: archiveNavigation
        case .genreMap: genreMapController
        case .stats: statsController
        case .settings: settingsController
        }
        guard let target, let index = viewControllers?.firstIndex(of: target) else { return }
        if index != selectedIndex { modalPresenter.dismissAll(from: self) }
        selectedIndex = index
    }

    /// 아카이브 · 지도 · 설정 순서.
    private func updateTabs() {
        let tabs = [archiveNavigation, genreMapController, statsController, settingsController].compactMap(\.self)
        setViewControllers(tabs, animated: false)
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
