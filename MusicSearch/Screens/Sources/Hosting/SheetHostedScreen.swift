import RIBs
import RIBsUIKit
import SwiftUI
import UIKit

/// 시트로 띄우는 화면(`StateViewContract`). 기록 시트에 쓴다.
/// 쓸어내리기를 `dismissAttemptAction`으로 알린다. `blocksDismiss`가 참인 상태에서는 시트가 내려가지 않고
/// 시도만 알린다(ARC-020: 바뀐 내용이 있으면 확인 창). 그대로 내려가면 Shared가 닫힘을 처리하도록 같은 동작을 보낸다.
@MainActor
public final class SheetHostedScreen<State: Equatable, Action, Content: View>: NSObject, StateViewContract,
    UIKitViewControllable, UIAdaptivePresentationControllerDelegate {
    public let model: ScreenModel<State, Action>
    public let uiviewController: UIViewController
    private let dismissAttemptAction: Action
    private let blocksDismiss: (State) -> Bool

    public var onAction: (@MainActor (Action) -> Void)? {
        get { model.onAction }
        set { model.onAction = newValue }
    }

    public init(
        dismissAttemptAction: Action,
        blocksDismiss: @escaping (State) -> Bool,
        @ViewBuilder content: (ScreenModel<State, Action>) -> Content
    ) {
        let model = ScreenModel<State, Action>()
        self.model = model
        self.dismissAttemptAction = dismissAttemptAction
        self.blocksDismiss = blocksDismiss
        uiviewController = ScreenHostingController(rootView: content(model))
        super.init()
        uiviewController.presentationController?.delegate = self
    }

    public func render(_ state: State) {
        model.state = state
        uiviewController.isModalInPresentation = blocksDismiss(state)
    }

    /// 쓸어내리기가 막혀 있을 때 사용자가 시도했다.
    public nonisolated func presentationControllerDidAttemptToDismiss(_ presentationController: UIPresentationController) {
        MainActor.assumeIsolated { model.send(dismissAttemptAction) }
    }

    /// 사용자가 시트를 내려 닫았다.
    public nonisolated func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        MainActor.assumeIsolated { model.send(dismissAttemptAction) }
    }
}
