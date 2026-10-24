import Testing
@testable import MSDesignSystem

@Suite struct DSPodiumCardTests {
    @Test func firstIsLargerAndRaised() {
        #expect(DSPodiumPlace.first.cardWidth == 124)
        #expect(DSPodiumPlace.first.artworkSide == 96)
        #expect(DSPodiumPlace.first.layoutScale == 1.05)
        #expect(DSPodiumPlace.first.verticalOffset == -14)
    }

    @Test(arguments: [DSPodiumPlace.second, .third])
    func othersAreSmallerAndLowered(_ place: DSPodiumPlace) {
        #expect(place.cardWidth == 104)
        #expect(place.layoutScale == 0.85)
        #expect(place.verticalOffset == 18)
    }

    @Test func reads() {
        #expect(DSPodiumCard.accessibilityText(place: .first, name: "Ariana Grande", trend: .flat) == "1위, Ariana Grande, 변동 없음")
    }
}
