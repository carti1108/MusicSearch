import MSDesignSystem
import SharedGenreMapDomain
import UIKit

/// 지도 점·이름·연결선 색(MAP-001). 라이트는 디자인 토큰 흑백, 다크는 연보라 톤에 아주 약한 빛 번짐이다.
enum GenreMapPalette {
    /// 위계별 점과 이름 색.
    static func color(for tier: GenreTier) -> UIColor {
        let light = GenreLabelStyle(tier: tier).color.uiColor
        let dark = darkTone(tier)
        return UIColor { $0.userInterfaceStyle == .dark ? dark : light.resolvedColor(with: $0) }
    }

    /// 탭하지 않은 연결선. 지도를 덮지 않게 연하게 그린다.
    static let line = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: 0x8C8CB8).withAlphaComponent(0.22)
            : DSColor.textDisabled.uiColor.resolvedColor(with: traits).withAlphaComponent(0.35)
    }

    /// 탭한 장르의 연결선.
    static let highlightedLine = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(hex: 0xCFCFF5).withAlphaComponent(0.8)
            : DSColor.textSecondary.uiColor.resolvedColor(with: traits)
    }

    /// 다크 모드 점 둘레 번짐. 아주 약하게만 주고, 원거리는 번지지 않는다.
    struct Halo: Equatable {
        /// 번짐 반지름 = 점 반지름 × 이 값.
        let radiusScale: CGFloat
        /// 점 가장자리에서의 번짐 진하기. 바깥으로 갈수록 0이 된다.
        let alpha: CGFloat
    }

    /// 번짐이 이보다 진해지지 않게 한다.
    static let maximumHaloAlpha: CGFloat = 0.2

    static func halo(for tier: GenreTier) -> Halo? {
        switch tier {
        case .mine: Halo(radiusScale: 2.5, alpha: 0.2)
        case .adjacentUnexplored: Halo(radiusScale: 2, alpha: 0.1)
        case .distant: nil
        }
    }

    /// 번짐 색. 연보라 빛.
    static let haloColor = UIColor(hex: 0xB4B4F0)

    /// 다크 모드 위계 색. 내 영역은 거의 흰색, 원거리는 어두운 회보라다.
    private static func darkTone(_ tier: GenreTier) -> UIColor {
        switch tier {
        case .mine: UIColor(hex: 0xEEEEFF)
        case .adjacentUnexplored: UIColor(hex: 0x9C9CC8)
        case .distant: UIColor(hex: 0x5E5E7A)
        }
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}
