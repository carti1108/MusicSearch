import SwiftUI

public enum DSSurfaceStrength: Sendable {
    case weak
    case medium
}

/// 콘텐츠 카드 표면의 색·그림자 값. 강도별 토큰을 한곳에서 고른다.
public struct DSSurfaceStyle: Equatable, Sendable {
    public let fill: DSColorToken
    public let stroke: DSColorToken
    public let shadow: DSColorToken
    public let shadowRadius: CGFloat
    public let shadowY: CGFloat
    /// 강도의 blur 토큰이 0보다 크면 재질(material) 위에 fill을 깐다.
    public let usesMaterial: Bool

    public init(_ strength: DSSurfaceStrength) {
        switch strength {
        case .weak:
            fill = DSColor.cardWeakFill
            stroke = DSColor.cardWeakStroke
            usesMaterial = DSEffect.cardWeakBlur > 0
        case .medium:
            fill = DSColor.cardMediumFill
            stroke = DSColor.cardMediumStroke
            usesMaterial = DSEffect.cardMediumBlur > 0
        }
        shadow = DSColor.cardShadow
        shadowRadius = DSEffect.cardShadowRadius
        shadowY = DSEffect.cardShadowY
    }
}

struct DSSurfaceModifier: ViewModifier {
    static let strokeWidth: CGFloat = 1

    let style: DSSurfaceStyle
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .clipShape(shape)
            .background {
                ZStack {
                    if style.usesMaterial {
                        shape.fill(.ultraThinMaterial)
                    }
                    shape.fill(style.fill.color)
                }
                .shadow(color: style.shadow.color, radius: style.shadowRadius, x: 0, y: style.shadowY)
            }
            .overlay {
                shape.strokeBorder(style.stroke.color, lineWidth: Self.strokeWidth)
            }
    }
}

/// 패딩과 카드 표면을 한 번에 입히는 컨테이너.
public struct DSGlassContainer<Content: View>: View {
    private let strength: DSSurfaceStrength
    private let cornerRadius: CGFloat
    private let content: Content

    public init(
        strength: DSSurfaceStrength = .weak,
        cornerRadius: CGFloat = DSRadius.lg,
        @ViewBuilder content: () -> Content
    ) {
        self.strength = strength
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    public var body: some View {
        content
            .padding(DSSpacing.md)
            .dsSurface(strength, cornerRadius: cornerRadius)
    }
}

@MainActor
public extension View {
    /// 콘텐츠 카드 표면. 카드 모양은 이 모디파이어로만 그린다.
    func dsSurface(_ strength: DSSurfaceStrength, cornerRadius: CGFloat = DSRadius.lg) -> some View {
        modifier(DSSurfaceModifier(style: DSSurfaceStyle(strength), cornerRadius: cornerRadius))
    }
}
