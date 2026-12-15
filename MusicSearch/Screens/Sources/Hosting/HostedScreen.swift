import MSDesignSystem
import RIBs
import RIBsUIKit
import SwiftUI
import UIKit

/// Shared 화면 계약(`StateViewContract`)을 SwiftUI 화면으로 잇는다. 화면마다 이 클래스에 뷰만 넣는다.
@MainActor
public final class HostedScreen<State: Equatable, Action, Content: View>: StateViewContract, UIKitViewControllable {
    public let model: ScreenModel<State, Action>
    public let uiviewController: UIViewController

    public var onAction: (@MainActor (Action) -> Void)? {
        get { model.onAction }
        set { model.onAction = newValue }
    }

    /// - Parameter systemBackAction: 쌓인 화면을 사용자가 가장자리 쓸기로 뺐을 때 보낼 동작. 뒤로 버튼과 같은 동작을 넣는다.
    public init(systemBackAction: Action? = nil, @ViewBuilder content: (ScreenModel<State, Action>) -> Content) {
        let model = ScreenModel<State, Action>()
        self.model = model
        let controller = ScreenHostingController(rootView: content(model))
        if let systemBackAction {
            controller.onSystemBack = { [weak model] in model?.send(systemBackAction) }
        }
        uiviewController = controller
    }

    public func render(_ state: State) {
        model.state = state
    }
}

/// 자식 화면을 시트로 띄우는 화면(`SlotViewContract`). 기록 화면의 검색, 지도의 크레이트에 쓴다.
/// 사용자가 시트를 내려 닫으면 `childDismissedAction`이 만든 동작을 보낸다. 코드로 닫을 때는 보내지 않는다.
@MainActor
public final class SlotHostedScreen<State: Equatable, Action, Slot, Content: View>: NSObject, SlotViewContract,
    UIKitViewControllable, UIAdaptivePresentationControllerDelegate {
    public let model: ScreenModel<State, Action>
    public let uiviewController: UIViewController
    private let childDismissedAction: (Slot) -> Action?
    private var children: [(controller: UIViewController, slot: Slot)] = []
    private let modalPresenter: any ModalPresenting

    public var onAction: (@MainActor (Action) -> Void)? {
        get { model.onAction }
        set { model.onAction = newValue }
    }

    public init(
        modalPresenter: any ModalPresenting = UIKitModalPresenter(),
        childDismissedAction: @escaping (Slot) -> Action?,
        @ViewBuilder content: (ScreenModel<State, Action>) -> Content
    ) {
        self.modalPresenter = modalPresenter
        let model = ScreenModel<State, Action>()
        self.model = model
        self.childDismissedAction = childDismissedAction
        uiviewController = ScreenHostingController(rootView: content(model))
    }

    public func render(_ state: State) {
        model.state = state
    }

    public func show(_ child: any ViewControllable, in slot: Slot) {
        let controller = child.uiviewController
        children.append((controller, slot))
        controller.presentationController?.delegate = self
        modalPresenter.present(controller, from: uiviewController)
    }

    public func hide(_ child: any ViewControllable) {
        let controller = child.uiviewController
        guard children.contains(where: { $0.controller === controller }) else { return }
        children.removeAll { $0.controller === controller }
        modalPresenter.dismiss(controller)
    }

    /// 사용자가 시트를 내려 닫았다.
    public func childDismissedByUser(_ controller: UIViewController) {
        guard let index = children.firstIndex(where: { $0.controller === controller }) else { return }
        let slot = children.remove(at: index).slot
        childDismissedAction(slot).map(model.send)
    }

    public nonisolated func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        MainActor.assumeIsolated {
            childDismissedByUser(presentationController.presentedViewController)
        }
    }
}

/// 쌓인 화면이 시스템 뒤로 가기(가장자리 쓸기)로 빠졌을 때 알림을 받는다.
@MainActor
public protocol SystemBackHandling: AnyObject {
    func didPopBySystem()
}

/// 화면 배경을 디자인 시스템 기본색으로 둔 호스팅 컨트롤러.
final class ScreenHostingController<Content: View>: UIHostingController<Content>, SystemBackHandling {
    var onSystemBack: (() -> Void)?

    func didPopBySystem() {
        onSystemBack?()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DSColor.backgroundBase.uiColor
    }
}
