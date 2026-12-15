import MSDesignSystem
import SharedGenreMapDomain
import UIKit

/// 지도 점·이름·연결선 색(MAP-001). 두 모드 모두 위계는 토큰 회색 단계로, 탭한 연결선·고른 장르·번짐만 포인트 색으로 그린다.
enum GenreMapPalette {
    /// 위계별 점과 이름 색.
    static func color(for tier: GenreTier) -> UIColor {
        GenreLabelStyle(tier: tier).color.uiColor
    }

    /// 탭하지 않은 연결선. 지도를 덮지 않게 연하게 그린다.
    static let line = UIColor { traits in
        DSColor.textDisabled.uiColor.resolvedColor(with: traits).withAlphaComponent(0.35)
    }

    /// 탭한 장르의 연결선.
    static let highlightedLine = DSColor.accentTint.uiColor

    /// 고른 장르의 점·이름 테두리.
    static let selection = DSColor.accentTint.uiColor

    /// 점 둘레 번짐. 아주 약하게만 주고, 원거리는 번지지 않는다.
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

    /// 번짐 색.
    static let haloColor = DSColor.accentTint.uiColor
}
