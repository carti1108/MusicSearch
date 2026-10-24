import Testing
@testable import MSDesignSystem

@Suite struct DSStatusViewsTests {
    @Test func emptyStateJoinsTitleAndMessage() {
        #expect(DSEmptyState.accessibilityText(title: "검색 결과가 없습니다", message: "다른 키워드로 검색해 보세요") == "검색 결과가 없습니다, 다른 키워드로 검색해 보세요")
    }

    @Test func emptyStateTitleOnly() {
        #expect(DSEmptyState.accessibilityText(title: "폴더가 없습니다", message: nil) == "폴더가 없습니다")
    }

    @Test func loadingLabel() {
        #expect(DSLoadingIndicator.accessibilityLabel == "불러오는 중")
    }
}
