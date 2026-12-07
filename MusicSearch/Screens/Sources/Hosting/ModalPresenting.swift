import UIKit

/// 화면을 시트로 띄우고 닫는 일. UIKit 전환은 실제 화면(scene)이 있어야 끝나므로 테스트는 대역으로 검증한다.
@MainActor
public protocol ModalPresenting: AnyObject {
    func present(_ controller: UIViewController, from presenter: UIViewController)
    func dismiss(_ controller: UIViewController)
}

/// UIKit의 present·dismiss를 그대로 부른다.
@MainActor
public final class UIKitModalPresenter: ModalPresenting {
    public init() {}

    public func present(_ controller: UIViewController, from presenter: UIViewController) {
        presenter.present(controller, animated: true)
    }

    public func dismiss(_ controller: UIViewController) {
        controller.presentingViewController?.dismiss(animated: true)
    }
}
