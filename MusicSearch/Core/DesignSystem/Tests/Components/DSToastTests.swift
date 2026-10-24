import Foundation
import Testing
@testable import MSDesignSystem

@Suite struct DSToastTests {
    @Test func durationWithoutAction() {
        #expect(DSToastItem(message: "보관함에 담았어요").displayDuration == .seconds(2.5))
    }

    @Test func durationWithAction() {
        #expect(DSToastItem(message: "보관함에 담았어요", kind: .success, actionTitle: "실행 취소").displayDuration == .seconds(4))
    }

    @Test func dismissesScheduledToast() {
        let item = DSToastItem(message: "A")
        #expect(DSToastDismissal.shouldDismiss(current: item, scheduledID: item.id))
    }

    @Test func doesNotDismissNewerToast() {
        let first = DSToastItem(message: "A"), second = DSToastItem(message: "B")
        #expect(DSToastDismissal.shouldDismiss(current: second, scheduledID: first.id) == false)
    }

    @Test func nothingToDismiss() {
        #expect(DSToastDismissal.shouldDismiss(current: nil, scheduledID: UUID()) == false)
    }

    @Test func voiceOverKeepsActionToastUntilHandled() {
        #expect(DSToastItem(message: "A", actionTitle: "실행 취소").autoDismissDuration(voiceOverEnabled: true) == nil)
    }

    @Test func voiceOverStillDismissesPlainToast() {
        #expect(DSToastItem(message: "A").autoDismissDuration(voiceOverEnabled: true) == .seconds(2.5))
    }
}
