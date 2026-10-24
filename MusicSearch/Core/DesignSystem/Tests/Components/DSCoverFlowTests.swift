import Testing
@testable import MSDesignSystem

@Suite struct DSCoverFlowTests {
    @Test func centerIsFrontmost() {
        let t = DSCoverFlow.transform(itemMidX: 200, centerX: 200, containerWidth: 400)
        #expect(t.alpha == 1)
        #expect(t.zIndex == 100)
        #expect(t.transform3D.m11 == 1)
    }

    @Test func edgeIsSmallestAndFaded() {
        let t = DSCoverFlow.transform(itemMidX: 0, centerX: 200, containerWidth: 400)
        #expect(t.alpha == 0.5)
        #expect(t.zIndex == 0)
    }

    @Test func sidesRotateOpposite() {
        let left = DSCoverFlow.transform(itemMidX: 100, centerX: 200, containerWidth: 400)
        let right = DSCoverFlow.transform(itemMidX: 300, centerX: 200, containerWidth: 400)
        #expect(left.transform3D.m13.sign != right.transform3D.m13.sign)
    }

    @Test func zeroWidthIsIdentity() {
        let t = DSCoverFlow.transform(itemMidX: 50, centerX: 0, containerWidth: 0)
        #expect(!t.transform3D.m11.isNaN)
        #expect(t.alpha == 1)
    }
}
