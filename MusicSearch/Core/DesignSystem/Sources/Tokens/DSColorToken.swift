import SwiftUI
import UIKit

/// 한 모드의 색. 성분은 sRGB 0...1 범위다.
public struct DSColorValue: Sendable, Hashable {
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

    var uiColor: UIColor {
        UIColor(red: CGFloat(red), green: CGFloat(green), blue: CGFloat(blue), alpha: CGFloat(alpha))
    }
}

/// 디자인 토큰 색. 다크·라이트 값을 갖고, 그릴 때 화면 모드에 맞는 값을 쓴다.
/// 값은 Figma 변수 `color/...`(다크)와 `light/color/...`(라이트)에서 생성된다.
public struct DSColorToken: Sendable, Hashable {
    public let dark: DSColorValue
    public let light: DSColorValue

    public init(dark: DSColorValue, light: DSColorValue) {
        self.dark = dark
        self.light = light
    }

    public var color: Color {
        Color(uiColor: uiColor)
    }

    public var uiColor: UIColor {
        let dark = dark.uiColor
        let light = light.uiColor
        return UIColor { $0.userInterfaceStyle == .light ? light : dark }
    }
}
