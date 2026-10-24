import CoreGraphics
import Testing
@testable import MSDesignSystem

@Suite struct DSTrackCardTests {
    @Test func overlaySizes() {
        #expect(DSTrackCard.frameSize(layout: .overlay, size: .medium) == CGSize(width: 220, height: 260))
        #expect(DSTrackCard.frameSize(layout: .overlay, size: .large) == CGSize(width: 300, height: 250))
    }

    @Test func captionArtwork() {
        #expect(DSTrackCard.frameSize(layout: .caption, size: .large) == CGSize(width: 200, height: 200))
    }
}
