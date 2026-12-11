import Testing
@testable import MSDesignSystem

@Suite struct DSBackdropTests {
    @Test func rainGradient() {
        #expect(DSBackdropRendering(source: .weather(.rain), reduceTransparency: false) == .gradient(top: DSColor.weatherRainTop, bottom: DSColor.weatherRainBottom))
    }

    @Test func reduceTransparencyIsSolid() {
        #expect(DSBackdropRendering(source: .artwork(.remote(nil)), reduceTransparency: true) == .solid)
    }

    @Test func 기본스타일이면_막은_바탕색65퍼센트인지() {
        #expect(DSBackdropVeil(style: .standard, isGlassAvailable: true) == .overlay(opacity: 0.65))
    }

    @Test func 글래스스타일이고글래스를쓸수있으면_막은_clear글래스인지() {
        #expect(DSBackdropVeil(style: .glass, isGlassAvailable: true) == .clearGlass)
    }

    @Test func 글래스스타일이고글래스를쓸수없으면_막은_바탕색35퍼센트인지() {
        #expect(DSBackdropVeil(style: .glass, isGlassAvailable: false) == .overlay(opacity: 0.35))
    }
}
