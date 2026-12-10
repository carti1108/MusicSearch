import CoreGraphics
import Testing
@testable import MSDesignSystem

/// 별점 입력: 위치 → 0.5 단위 점수, 점수 → 별 채움.
final class DSStarRatingTests {
    private let width: CGFloat = 200

    @Test func 첫별왼쪽반을누르면_점수는0점5인지() {
        // given / when
        let value = DSStarRating.value(at: 10, width: width, current: 3)

        // then
        #expect(value == 0.5)
    }

    @Test func 셋째별오른쪽반을누르면_점수는3점인지() {
        // given / when
        let value = DSStarRating.value(at: 110, width: width, current: 1)

        // then
        #expect(value == 3)
    }

    @Test func 넷째별왼쪽반을누르면_점수는3점5인지() {
        // given / when
        let value = DSStarRating.value(at: 125, width: width, current: 1)

        // then
        #expect(value == 3.5)
    }

    @Test func 너비밖을누르면_점수는0점5와5점사이로막는지() {
        // given / when
        let values = [DSStarRating.value(at: -30, width: width, current: 3), DSStarRating.value(at: 260, width: width, current: 3)]

        // then
        #expect(values == [0.5, 5])
    }

    @Test func 점수가0점5일때_같은자리를누르면_0점이되는지() {
        // given
        let current = 0.5

        // when
        let value = DSStarRating.value(at: 10, width: width, current: current)

        // then
        #expect(value == 0)
    }

    @Test func 점수가2점5일때_별채움은_둘가득하나반둘빈칸인지() {
        #expect((0..<5).map { DSStarRating.fill(ofStar: $0, rating: 2.5) } == [.full, .full, .half, .empty, .empty])
    }
}
