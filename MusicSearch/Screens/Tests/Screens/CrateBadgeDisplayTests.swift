@testable import IOSScreens
import Testing

/// 아카이브 상단 크레이트 버튼의 곡 수(DIG-004-J).
final class CrateBadgeDisplayTests {
    @Test(arguments: [(0, nil), (1, "1"), (99, "99"), (100, "99+")] as [(Int, String?)])
    func 담은곡수가정해졌을때_배지는_0곡이면없고100곡부터줄여쓰는지(count: Int, text: String?) {
        // when / then
        #expect(CrateBadgeDisplay.text(count) == text)
    }

    @Test(arguments: [(0, "크레이트"), (120, "크레이트, 담은 곡 120곡")])
    func 담은곡수가정해졌을때_버튼을읽으면_줄이지않은곡수를읽는지(count: Int, label: String) {
        // when / then
        #expect(CrateBadgeDisplay.accessibilityLabel(count) == label)
    }
}
