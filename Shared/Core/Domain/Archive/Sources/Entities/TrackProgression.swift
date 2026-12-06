/// 곡 전개 평가 3요소(ARC-002). 기본값은 모두 false.
public struct TrackProgression: Equatable, Sendable {
    public let isIntroGood: Bool
    public let isGoodUntilMiddle: Bool
    public let isGoodUntilEnd: Bool

    public init(isIntroGood: Bool = false, isGoodUntilMiddle: Bool = false, isGoodUntilEnd: Bool = false) {
        self.isIntroGood = isIntroGood
        self.isGoodUntilMiddle = isGoodUntilMiddle
        self.isGoodUntilEnd = isGoodUntilEnd
    }
}
