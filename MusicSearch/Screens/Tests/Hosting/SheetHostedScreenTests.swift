import IOSScreens
import SwiftUI
import Testing
import UIKit

private enum TestAction: Equatable {
    case dismissAttempted
}

/// 시트로 띄우는 화면의 쓸어내리기 처리(ARC-020).
@MainActor
final class SheetHostedScreenTests {
    private func makeScreen() -> SheetHostedScreen<Int, TestAction, EmptyView> {
        SheetHostedScreen(dismissAttemptAction: .dismissAttempted, blocksDismiss: { $0 > 0 }) { _ in EmptyView() }
    }

    @Test func 닫기를막을상태를render하면_시트쓸어내리기를막는지() {
        // given
        let screen = makeScreen()

        // when
        screen.render(1)

        // then
        #expect(screen.uiviewController.isModalInPresentation)
    }

    @Test func 닫기를막지않을상태를render하면_시트쓸어내리기를허용하는지() {
        // given
        let screen = makeScreen()
        screen.render(1)

        // when
        screen.render(0)

        // then
        #expect(screen.uiviewController.isModalInPresentation == false)
    }

    @Test func 쓸어내리기가막혀있을때_사용자가시도하면_닫기시도동작을보내는지() throws {
        // given
        let screen = makeScreen()
        var received: [TestAction] = []
        screen.onAction = { received.append($0) }
        let presentation = try #require(screen.uiviewController.presentationController)

        // when
        screen.presentationControllerDidAttemptToDismiss(presentation)

        // then
        #expect(received == [.dismissAttempted])
    }

    @Test func 쓸어내리기가허용될때_사용자가내려닫으면_닫기시도동작을보내는지() throws {
        // given
        let screen = makeScreen()
        var received: [TestAction] = []
        screen.onAction = { received.append($0) }
        let presentation = try #require(screen.uiviewController.presentationController)

        // when
        screen.presentationControllerDidDismiss(presentation)

        // then
        #expect(received == [.dismissAttempted])
    }
}
