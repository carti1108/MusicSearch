import SwiftUI
import UIKit

/// 디자인 토큰 색. 성분은 sRGB 0...1 범위다.
public struct DSColorToken: Sendable, Hashable {
    public let red: Double
    public let green: Double
    public let blue: Double
    public let alpha: Double

    /// - Parameters:
    ///   - rgb: `0xRRGGBB` 형식의 24비트 색
    ///   - alpha: 0...1 불투명도
    public init(rgb: UInt32, alpha: Double) {
        self.red = Double((rgb >> 16) & 0xFF) / 255
        self.green = Double((rgb >> 8) & 0xFF) / 255
        self.blue = Double(rgb & 0xFF) / 255
        self.alpha = alpha
    }

    /// 그릴 때 라이트·다크에 맞춰 흑백 팔레트 값을 고른다.
    public var color: Color {
        Color(uiColor: uiColor)
    }

    public var uiColor: UIColor {
        UIColor { resolved(isLight: $0.userInterfaceStyle == .light).staticUIColor }
    }

    var staticUIColor: UIColor {
        UIColor(red: CGFloat(red), green: CGFloat(green), blue: CGFloat(blue), alpha: CGFloat(alpha))
    }
}
