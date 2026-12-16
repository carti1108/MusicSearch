import CoreGraphics
@testable import IOSScreens
import Testing

/// 칩 줄바꿈 배치.
final class FlowLayoutTests {
    @Test func 폭이남을때_칩은_한줄에놓이는지() {
        // given
        let sizes = [CGSize(width: 40, height: 20), CGSize(width: 40, height: 20)]

        // when
        let origins = FlowLayout.origins(sizes: sizes, maxWidth: 100, spacing: 8)

        // then
        #expect(origins == [CGPoint(x: 0, y: 0), CGPoint(x: 48, y: 0)])
    }

    @Test func 폭이모자랄때_다음칩은_다음줄로가는지() {
        // given
        let sizes = [CGSize(width: 60, height: 20), CGSize(width: 60, height: 30), CGSize(width: 30, height: 20)]

        // when
        let origins = FlowLayout.origins(sizes: sizes, maxWidth: 100, spacing: 8)

        // then
        #expect(origins == [CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 28), CGPoint(x: 68, y: 28)])
    }
}
