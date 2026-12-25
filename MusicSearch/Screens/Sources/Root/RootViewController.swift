import MSDesignSystem
import RIBs
import RIBsUIKit
import SharedAppRoot
import UIKit

/// iOS 셸(결정 1): 아카이브 · 지도 · 통계 · 설정 탭, 탭마다 따로 쌓기, 모달.
/// 뒤로 가기·닫기는 각 화면의 버튼이 Shared에 알리고 Shared가 `hide`를 부른다.
/// 가장자리 쓸기로 화면이 빠지면 그 화면(`SystemBackHandling`)에 알려 뒤로 버튼과 같은 동작을 Shared에 보내게 한다.
@MainActor
public final class RootViewController: UITabBarController, RootViewControllable, UIKitViewControllable,
    UINavigationControllerDelegate, UIGestureRecognizerDelegate {
    private let navigations: [RootTab: UINavigationController]
    /// Shared가 알고 있는 탭별 쌓기 순서. 시스템이 뺀 화면을 찾는 데 쓴다.
    private var knownStacks: [RootTab: [UIViewController]] = [:]
    /// 앞 전환이 끝나기 전에 쌓은 화면. UIKit이 앞 전환의 `didShow`가 지난 뒤에야 스택에 넣으므로 빠진 화면으로 알리지 않게 구분한다.
    private var waitingControllers: [UIViewController] = []
    private var modalControllers: [UIViewController] = []
    private let animated: Bool
    private let modalPresenter: any ModalPresenting

    /// `animated`는 테스트가 쌓기 전환을 바로 끝내려고 끈다.
    public init(animated: Bool = true, modalPresenter: any ModalPresenting = UIKitModalPresenter()) {
        self.animated = animated
        self.modalPresenter = modalPresenter
        navigations = Dictionary(uniqueKeysWithValues: RootTab.allCases.map { ($0, UINavigationController()) })
        super.init(nibName: nil, bundle: nil)
        for (index, tab) in RootTab.allCases.enumerated() {
            let navigation = navigation(for: tab)
            navigation.tabBarItem = tab.makeTabBarItem(tag: index)
            navigation.setNavigationBarHidden(true, animated: false)
            navigation.delegate = self
            // 내비게이션 바를 숨기면 시스템 뒤로 제스처가 멈추므로 대리자를 직접 둔다. 제스처는 뷰를 불러온 뒤에 생긴다.
            navigation.loadViewIfNeeded()
            navigation.interactivePopGestureRecognizer?.delegate = self
            navigation.interactivePopGestureRecognizer?.isEnabled = true
        }
        tabBar.tintColor = DSColor.tabBarSelected.uiColor
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    /// 그 탭의 스택. 탭은 모두 생성할 때 만든다.
    public func navigation(for tab: RootTab) -> UINavigationController {
        guard let navigation = navigations[tab] else { preconditionFailure("내비게이션이 없는 탭: \(tab)") }
        return navigation
    }

    public func show(_ child: any ViewControllable, in slot: RootSlot) {
        let controller = child.uiviewController
        switch slot {
        case .tab(let tab):
            setStack([controller], in: tab, animated: false)
            updateTabs()
        case .stack(let tab):
            notifySystemPops(in: tab)
            knownStacks[tab, default: []].append(controller)
            waitIfTransitioning(controller, in: tab)
            navigation(for: tab).pushViewController(controller, animated: animated)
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
        waitingControllers.removeAll { $0 === controller }
        if let index = modalControllers.firstIndex(of: controller) {
            modalControllers.remove(at: index)
            modalPresenter.dismiss(controller)
        } else if let tab = RootTab.allCases.first(where: { navigation(for: $0).viewControllers.contains(controller) }) {
            // 위에 쌓인 화면도 함께 뺀다. 첫 화면이면 탭도 없앤다.
            let remaining = Array(navigation(for: tab).viewControllers.prefix { $0 !== controller })
            setStack(remaining, in: tab, animated: animated && !remaining.isEmpty)
            if remaining.isEmpty { updateTabs() }
        }
    }

    public func replace(_ old: any ViewControllable, with child: any ViewControllable, in tab: RootTab) {
        notifySystemPops(in: tab)
        let oldController = old.uiviewController
        let newController = child.uiviewController
        let remaining = navigation(for: tab).viewControllers.prefix { $0 !== oldController }
        waitIfTransitioning(newController, in: tab)
        setStack(remaining + [newController], in: tab, animated: animated)
    }

    public func navigationController(
        _ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool
    ) {
        guard let tab = tab(of: navigationController) else { return }
        waitingControllers.removeAll(where: navigationController.viewControllers.contains)
        notifySystemPops(in: tab)
    }

    /// Shared가 모르는 사이 빠진 화면(가장자리 쓸기)에 뒤로를 알린다. 위 화면부터 알린다.
    /// 전환이 끝났을 때 부른다. 전환이 끝나기 전에 새 화면을 쌓으면 Shared가 새 화면을 떼지 않게 쌓기 전에도 부른다.
    private func notifySystemPops(in tab: RootTab) {
        let current = navigation(for: tab).viewControllers
        let missing = knownStacks[tab, default: []].filter { !current.contains($0) }
        let popped = missing.filter { !waitingControllers.contains($0) }
        knownStacks[tab] = current + missing.filter(waitingControllers.contains)
        for controller in popped.reversed() {
            (controller as? any SystemBackHandling)?.didPopBySystem()
        }
    }

    /// 제스처가 속한 탭의 첫 화면에서는 뒤로 제스처를 시작하지 않는다.
    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let navigation = navigations.values.first(where: { $0.interactivePopGestureRecognizer === gestureRecognizer }) else {
            return false
        }
        return navigation.viewControllers.count > 1
    }

    public var visibleTab: RootTab {
        tab(of: selectedViewController) ?? .archive
    }

    /// 다른 탭으로 옮기면 지금 탭 위에 뜬 시트가 새 탭을 가리지 않게 모두 닫는다.
    public func select(_ tab: RootTab) {
        guard let index = viewControllers?.firstIndex(of: navigation(for: tab)) else { return }
        if index != selectedIndex { modalPresenter.dismissAll(from: self) }
        selectedIndex = index
    }

    public func dismissSheets() {
        modalPresenter.dismissAll(from: self)
    }

    private func waitIfTransitioning(_ controller: UIViewController, in tab: RootTab) {
        guard navigation(for: tab).transitionCoordinator != nil else { return }
        waitingControllers.append(controller)
    }

    private func setStack(_ controllers: [UIViewController], in tab: RootTab, animated: Bool) {
        knownStacks[tab] = controllers
        navigation(for: tab).setViewControllers(controllers, animated: animated)
    }

    private func tab(of controller: UIViewController?) -> RootTab? {
        navigations.first { $0.value === controller }?.key
    }

    /// 첫 화면이 붙은 탭만 `RootTab` 순서로 보인다.
    private func updateTabs() {
        let tabs = RootTab.allCases.map(navigation(for:)).filter { !$0.viewControllers.isEmpty }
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

private extension RootTab {
    @MainActor
    func makeTabBarItem(tag: Int) -> UITabBarItem {
        let (title, symbol) = switch self {
        case .archive: ("아카이브", "square.stack.fill")
        case .genreMap: ("지도", "map.fill")
        case .stats: ("통계", "chart.bar.fill")
        case .settings: ("설정", "gearshape.fill")
        }
        return UITabBarItem(title: title, image: UIImage(systemName: symbol), tag: tag)
    }
}
