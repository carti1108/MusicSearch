import CoreGraphics
@testable import IOSScreens
import Testing

private func overlapsAny(_ frames: [CGRect]) -> Bool {
    for i in frames.indices {
        for j in frames.indices where j > i && frames[i].intersects(frames[j]) {
            return true
        }
    }
    return false
}

/// 지도 글자가 겹치면 서로 밀어낸다(MAP-001).
struct GenreLabelLayoutTests {
    @Test func 두글자가겹쳤을때_풀면_서로겹치지않는지() {
        // given
        let frames = [CGRect(x: 0, y: 0, width: 100, height: 20), CGRect(x: 50, y: 10, width: 100, height: 20)]

        // when
        let result = GenreLabelLayout.separate(frames)

        // then
        #expect(overlapsAny(result) == false)
    }

    @Test func 글자가떨어져있을때_풀면_자리를그대로두는지() {
        // given
        let frames = [CGRect(x: 0, y: 0, width: 100, height: 20), CGRect(x: 0, y: 100, width: 100, height: 20)]

        // when
        let result = GenreLabelLayout.separate(frames)

        // then
        #expect(result == frames)
    }

    @Test func 여러글자가한자리에모였을때_풀면_모두겹치지않는지() {
        // given
        let frames = Array(repeating: CGRect(x: 500, y: 500, width: 80, height: 20), count: 6)

        // when
        let result = GenreLabelLayout.separate(frames)

        // then
        #expect(overlapsAny(result) == false)
    }

    @Test func 두글자가위아래로조금겹쳤을때_풀면_겹친만큼만위아래로벌리는지() {
        // given
        let frames = [CGRect(x: 0, y: 0, width: 100, height: 20), CGRect(x: 0, y: 16, width: 100, height: 20)]

        // when
        let result = GenreLabelLayout.separate(frames)

        // then
        #expect(result.map(\.minX) == [0, 0])
        #expect(result[1].minY - result[0].maxY == GenreLabelLayout.gap)
    }
}
