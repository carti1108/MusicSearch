import Testing
@testable import MSDesignSystem

@Suite struct DSSearchFieldTests {
    @Test func clearHiddenWhenEmpty() {
        #expect(DSSearchField.showsClearButton(for: "") == false)
    }

    @Test func clearShownWhenTyped() {
        #expect(DSSearchField.showsClearButton(for: "S") == true)
    }
}
