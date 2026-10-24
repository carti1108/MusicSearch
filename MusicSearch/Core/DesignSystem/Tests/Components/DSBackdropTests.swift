import Testing
@testable import MSDesignSystem

@Suite struct DSBackdropTests {
    @Test func rainGradient() {
        #expect(DSBackdropRendering(source: .weather(.rain), reduceTransparency: false) == .gradient(top: DSColor.weatherRainTop, bottom: DSColor.weatherRainBottom))
    }

    @Test func reduceTransparencyIsSolid() {
        #expect(DSBackdropRendering(source: .artwork(.remote(nil)), reduceTransparency: true) == .solid)
    }
}
