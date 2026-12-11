import Testing
@testable import MSDesignSystem

struct DSPressStyleTests {
    @Test func 누르지않았을때_모양은_그대로인지() {
        // when / then
        #expect(DSPressFeedback(effect: .grow, isPressed: false, reduceMotion: false) == .identity)
    }

    @Test(arguments: [(DSPressEffect.grow, 1.08), (DSPressEffect.subtle, 1.03)])
    func 커지는효과일때_누르면_정한배율로커지는지(effect: DSPressEffect, scale: Double) {
        // when
        let feedback = DSPressFeedback(effect: effect, isPressed: true, reduceMotion: false)

        // then
        #expect(feedback == DSPressFeedback(scale: scale, opacity: 1, isHighlighted: false))
    }

    @Test(arguments: [DSPressEffect.grow, DSPressEffect.subtle])
    func 동작줄이기가켜져있을때_누르면_커지지않고흐려지는지(effect: DSPressEffect) {
        // when
        let feedback = DSPressFeedback(effect: effect, isPressed: true, reduceMotion: true)

        // then
        #expect(feedback == DSPressFeedback(scale: 1, opacity: DSPressFeedback.reducedMotionOpacity, isHighlighted: false))
    }

    @Test func 행강조효과일때_누르면_배경만강조하는지() {
        // when
        let feedback = DSPressFeedback(effect: .highlight, isPressed: true, reduceMotion: false)

        // then
        #expect(feedback == DSPressFeedback(scale: 1, opacity: 1, isHighlighted: true))
    }

    @Test func 글래스버튼일때_효과는_시스템에맡기는지() {
        // when / then
        #expect(DSPressEffect.forButton(background: .glass, supportsInteractiveGlass: true) == .none)
        #expect(DSPressEffect.forButton(background: .glass, supportsInteractiveGlass: false) == .grow)
        #expect(DSPressEffect.forButton(background: .color(DSColor.accentPrimary), supportsInteractiveGlass: true) == .grow)
    }
}
