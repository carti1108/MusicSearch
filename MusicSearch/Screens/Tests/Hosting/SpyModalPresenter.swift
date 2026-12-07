import IOSScreens
import UIKit

/// 띄우고 닫으라고 한 화면을 기록하는 대역.
@MainActor
final class SpyModalPresenter: ModalPresenting {
    private(set) var presented: [(controller: UIViewController, presenter: UIViewController)] = []
    private(set) var dismissed: [UIViewController] = []

    func present(_ controller: UIViewController, from presenter: UIViewController) {
        presented.append((controller, presenter))
    }

    func dismiss(_ controller: UIViewController) {
        dismissed.append(controller)
    }
}
