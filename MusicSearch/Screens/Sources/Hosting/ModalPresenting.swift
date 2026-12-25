import UIKit

/// 화면을 시트로 띄우고 닫는 일. UIKit 전환은 실제 화면(scene)이 있어야 끝나므로 테스트는 대역으로 검증한다.
@MainActor
public protocol ModalPresenting: AnyObject {
    func present(_ controller: UIViewController, from presenter: UIViewController)
    func dismiss(_ controller: UIViewController)
    /// `presenter` 위에 겹쳐 뜬 시트를 한 번에 닫는다. SwiftUI 화면이 직접 띄운 시트도 닫는다.
    func dismissAll(from presenter: UIViewController)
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

    /// 아래 시트와 함께 내려가는 중이면 그대로 둔다.
    public func dismiss(_ controller: UIViewController) {
        guard !isBeingDismissedWithPresenters(controller) else { return }
        controller.presentingViewController?.dismiss(animated: true)
    }

    public func dismissAll(from presenter: UIViewController) {
        guard presenter.presentedViewController != nil else { return }
        presenter.dismiss(animated: true)
    }

    private func isBeingDismissedWithPresenters(_ controller: UIViewController) -> Bool {
        sequence(first: controller, next: \.presentingViewController).contains { $0.isBeingDismissed }
    }
}
