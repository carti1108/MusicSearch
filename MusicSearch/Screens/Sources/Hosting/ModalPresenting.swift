import UIKit

/// 화면을 시트로 띄우고 닫는 일. UIKit 전환은 실제 화면(scene)이 있어야 끝나므로 테스트는 대역으로 검증한다.
@MainActor
public protocol ModalPresenting: AnyObject {
    func present(_ controller: UIViewController, from presenter: UIViewController)
    func dismiss(_ controller: UIViewController)
}

/// UIKit의 present·dismiss를 부른다. 화면이 이미 시트를 띄우고 있으면 그 위에 띄운다
/// (지도의 세부장르 시트 위 크레이트).
@MainActor
public final class UIKitModalPresenter: ModalPresenting {
    public init() {}

    public func present(_ controller: UIViewController, from presenter: UIViewController) {
        var top = presenter
        while let presented = top.presentedViewController, !presented.isBeingDismissed {
            top = presented
        }
        top.present(controller, animated: true)
    }

    public func dismiss(_ controller: UIViewController) {
        controller.presentingViewController?.dismiss(animated: true)
    }
}
