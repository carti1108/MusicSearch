import SwiftUI

/// 별 다섯 개로 0.5 단위 점수를 고르는 입력. 누르거나 끌어서 채우고, VoiceOver는 조절 동작으로 0.5씩 바꾼다.
public struct DSStarRating: View {
    public enum StarFill: Equatable, Sendable {
        case full
        case half
        case empty
    }

    static let starCount = 5
    static let step = 0.5
    static let starSide: CGFloat = 32
    static let starSpacing: CGFloat = 4
    /// 이보다 적게 움직이면 끌기가 아니라 누르기로 본다.
    static let tapTolerance: CGFloat = 4

    private let rating: Double
    private let onChange: (Double) -> Void

    public init(rating: Double, onChange: @escaping (Double) -> Void) {
        self.rating = rating
        self.onChange = onChange
    }

    public var body: some View {
        HStack(spacing: Self.starSpacing) {
            ForEach(0..<Self.starCount, id: \.self) { index in
                Self.fill(ofStar: index, rating: rating).icon
                    .resizable()
                    .scaledToFit()
                    .frame(width: Self.starSide, height: Self.starSide)
                    .foregroundStyle(starColor(index).color)
            }
        }
        .overlay { GeometryReader { proxy in touchArea(width: proxy.size.width) } }
        // 0.5점 단위로 값이 바뀔 때마다 가볍게 짚는다.
        .sensoryFeedback(.selection, trigger: rating)
        .accessibilityElement()
        .accessibilityLabel("평점")
        .accessibilityValue(Self.accessibilityText(rating))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onChange(min(rating + Self.step, Double(Self.starCount)))
            case .decrement: onChange(max(rating - Self.step, 0))
            @unknown default: break
            }
        }
    }

    private func touchArea(width: CGFloat) -> some View {
        Color.clear
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        guard abs(drag.translation.width) > Self.tapTolerance else { return }
                        onChange(Self.value(at: drag.location.x, width: width, current: nil))
                    }
                    .onEnded { drag in
                        guard abs(drag.translation.width) <= Self.tapTolerance else { return }
                        onChange(Self.value(at: drag.location.x, width: width, current: rating))
                    }
            )
    }

    private func starColor(_ index: Int) -> DSColorToken {
        Self.fill(ofStar: index, rating: rating) == .empty ? DSColor.textDisabled : DSColor.textSecondary
    }

    /// `x` 위치의 점수. 별 왼쪽 반은 .5, 오른쪽 반은 정수다. 0.5에서 같은 자리를 다시 누르면(`current`가 0.5) 0으로 지운다.
    static func value(at x: CGFloat, width: CGFloat, current: Double?) -> Double {
        guard width > 0 else { return current ?? 0 }
        let halfWidth = width / CGFloat(starCount) / 2
        let halfSteps = min(max(Int((x / halfWidth).rounded(.up)), 1), starCount * 2)
        let value = Double(halfSteps) * step
        return value == step && current == step ? 0 : value
    }

    static func fill(ofStar index: Int, rating: Double) -> StarFill {
        let remainder = rating - Double(index)
        if remainder >= 1 { return .full }
        return remainder >= step ? .half : .empty
    }

    static func accessibilityText(_ rating: Double) -> String {
        "\(String(format: "%.1f", rating))점"
    }
}

private extension DSStarRating.StarFill {
    var icon: Image {
        switch self {
        case .full: DSIcon.star.image
        case .half: DSIcon.starHalf.image
        case .empty: DSIcon.starEmpty.image
        }
    }
}
