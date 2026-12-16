@testable import IOSScreens
import SharedFeatureSearchInterface
import Testing

/// 검색 결과 하트 토스트 문구(ARC-003-D).
final class SearchDisplayTests {
    @Test func 하트로저장했을때_토스트문구는_담았어요인지() {
        // given
        let feedback = SearchHeartFeedback(kind: .saved, sequence: 1)

        // when
        let message = SearchDisplay.toastMessage(feedback)

        // then
        #expect(message == "아카이브에 담았어요")
    }

    @Test func 하트로지웠을때_토스트문구는_뺐어요인지() {
        // given
        let feedback = SearchHeartFeedback(kind: .removed, sequence: 1)

        // when
        let message = SearchDisplay.toastMessage(feedback)

        // then
        #expect(message == "아카이브에서 뺐어요")
    }
}
