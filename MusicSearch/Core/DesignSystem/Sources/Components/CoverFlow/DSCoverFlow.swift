import QuartzCore

public struct DSCoverFlowItemTransform: Equatable {
    public let transform3D: CATransform3D
    public let alpha: CGFloat
    public let zIndex: Int

    public static func == (lhs: Self, rhs: Self) -> Bool {
        CATransform3DEqualToTransform(lhs.transform3D, rhs.transform3D)
            && lhs.alpha == rhs.alpha
            && lhs.zIndex == rhs.zIndex
    }
}

/// 커버플로우 캐러셀의 항목 변환. 날씨·디깅 화면의 컬렉션 뷰 레이아웃이 같이 쓴다.
public enum DSCoverFlow {
    static let minimumScaleReduction: CGFloat = 0.25
    static let maximumAngle: CGFloat = .pi / 4.5
    static let perspective: CGFloat = -1 / 500
    static let minimumAlphaReduction: CGFloat = 0.5
    static let maximumZIndex: CGFloat = 100

    /// - Parameters:
    ///   - itemMidX: 항목 가운데 x
    ///   - centerX: 보이는 영역 가운데 x
    ///   - containerWidth: 보이는 영역 폭. 0 이하이면 항등 변환을 돌려준다.
    public static func transform(itemMidX: CGFloat, centerX: CGFloat, containerWidth: CGFloat) -> DSCoverFlowItemTransform {
        let progress = containerWidth > 0
            ? min(abs(itemMidX - centerX) / (containerWidth / 2), 1)
            : 0
        let isLeft = itemMidX < centerX
        let scale = 1 - progress * minimumScaleReduction
        let angle = progress * maximumAngle * (isLeft ? 1 : -1)

        var transform = CATransform3DIdentity
        transform.m34 = perspective
        transform = CATransform3DRotate(transform, angle, 0, 1, 0)
        transform = CATransform3DScale(transform, scale, scale, 1)

        return DSCoverFlowItemTransform(
            transform3D: transform,
            alpha: 1 - progress * minimumAlphaReduction,
            zIndex: Int((1 - progress) * maximumZIndex)
        )
    }
}
