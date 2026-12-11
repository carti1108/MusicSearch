import IOSScreens
import RIBs
import RIBsUIKit
import SwiftUI
import Testing
import UIKit

@MainActor
private final class TestScreen: UIKitViewControllable {
    let uiviewController = UIViewController()
}

private enum TestAction: Equatable {
    case tapped
    case childDismissed
}

private enum TestSlot {
    case child
}

/// Shared 화면 계약을 SwiftUI 화면으로 잇는 호스팅(#43).
@MainActor
final class HostedScreenTests {
    @Test func 화면이있을때_render하면_모델상태가바뀌는지() {
        // given
        let screen = HostedScreen<Int, TestAction, EmptyView> { _ in EmptyView() }

        // when
        screen.render(3)

        // then
        #expect(screen.model.state == 3)
    }

    @Test func 시스템뒤로동작이있는화면일때_시스템이뒤로빼면_그동작을보내는지() throws {
        // given
        let screen = HostedScreen<Int, TestAction, EmptyView>(systemBackAction: .tapped) { _ in EmptyView() }
        var received: [TestAction] = []
        screen.onAction = { received.append($0) }
        let handler = try #require(screen.uiviewController as? any SystemBackHandling)

        // when
        handler.didPopBySystem()

        // then
        #expect(received == [.tapped])
    }

    @Test func 동작처리기가있을때_뷰가동작을보내면_onAction으로나가는지() {
        // given
        let screen = HostedScreen<Int, TestAction, EmptyView> { _ in EmptyView() }
        var received: [TestAction] = []
        screen.onAction = { received.append($0) }

        // when
        screen.model.send(.tapped)

        // then
        #expect(received == [.tapped])
    }

    @Test func 자식자리가있는화면일때_자식을보이면_이화면위에시트로띄우는지() {
        // given
        let presenter = SpyModalPresenter()
        let screen = SlotHostedScreen<Int, TestAction, TestSlot, EmptyView>(modalPresenter: presenter, childDismissedAction: { _ in .childDismissed }) { _ in EmptyView() }
        let child = TestScreen()

        // when
        screen.show(child, in: .child)

        // then
        #expect(presenter.presented.map(\.controller) == [child.uiviewController])
        #expect(presenter.presented.first?.presenter === screen.uiviewController)
    }

    @Test func 자식시트가떠있을때_숨기면_그시트를닫는지() {
        // given
        let presenter = SpyModalPresenter()
        let screen = SlotHostedScreen<Int, TestAction, TestSlot, EmptyView>(modalPresenter: presenter, childDismissedAction: { _ in .childDismissed }) { _ in EmptyView() }
        let child = TestScreen()
        screen.show(child, in: .child)

        // when
        screen.hide(child)

        // then
        #expect(presenter.dismissed == [child.uiviewController])
    }

    @Test func 자식시트가떠있을때_사용자가내려닫으면_닫힘동작을보내는지() {
        // given
        let screen = SlotHostedScreen<Int, TestAction, TestSlot, EmptyView>(modalPresenter: SpyModalPresenter(), childDismissedAction: { _ in .childDismissed }) { _ in EmptyView() }
        var received: [TestAction] = []
        screen.onAction = { received.append($0) }
        let child = TestScreen()
        screen.show(child, in: .child)

        // when
        screen.childDismissedByUser(child.uiviewController)

        // then
        #expect(received == [.childDismissed])
    }
}
