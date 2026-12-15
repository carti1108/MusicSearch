@testable import IOSScreens
import SharedArchiveDomain
import SharedFeatureMyChecklistInterface
import Testing

/// 내 체크리스트 화면 글자(ARC-022).
struct MyChecklistDisplayTests {
    @Test func 항목이름이있을때_지우기확인문구는_이름을넣은문장인지() {
        #expect(MyChecklistDisplay.deleteMessage(name: "인트로") == "'인트로' 체크를 지우면 모든 기록에서 이 체크가 사라져요")
    }

    @Test func 중복이름일때_안내문구는_이미있는이름인지() {
        #expect(MyChecklistDisplay.message(for: .duplicateName) == "이미 있는 이름이에요")
    }

    @Test func 긴이름일때_안내문구는_20자까지인지() {
        #expect(MyChecklistDisplay.message(for: .nameTooLong) == "20자까지 쓸 수 있어요")
    }

    @Test func 빈이름이거나문제없을때_안내문구는_없는지() {
        #expect(MyChecklistDisplay.message(for: .emptyName) == nil)
        #expect(MyChecklistDisplay.message(for: nil) == nil)
    }

}
