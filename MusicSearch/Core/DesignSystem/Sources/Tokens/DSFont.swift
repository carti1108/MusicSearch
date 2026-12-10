import CoreText
import UIKit

/// 앱 기본 글꼴 프리텐다드(SIL OFL 1.1, `Resources/Fonts`). 처음 쓸 때 한 번 등록한다.
enum DSFont {
    static let fileNames = ["Regular", "Medium", "SemiBold", "ExtraBold", "Black"].map { "Pretendard-\($0)" }

    private static let registration: Void = {
        let urls = fileNames.compactMap { Bundle.module.url(forResource: $0, withExtension: "otf") }
        CTFontManagerRegisterFontURLs(urls as CFArray, .process, true, nil)
    }()

    /// 굵기에 맞는 프리텐다드. 등록에 실패하면 시스템 글꼴을 쓴다.
    static func pretendard(ofSize size: CGFloat, weight: UIFont.Weight) -> UIFont {
        _ = registration
        return UIFont(name: name(for: weight), size: size) ?? .systemFont(ofSize: size, weight: weight)
    }

    /// 들고 있는 다섯 굵기 중 가장 가까운 것. 가는 쪽은 Regular, 굵은 쪽은 Black으로 모은다.
    static func name(for weight: UIFont.Weight) -> String {
        switch weight.rawValue {
        case ..<UIFont.Weight.medium.rawValue: "Pretendard-Regular"
        case ..<UIFont.Weight.semibold.rawValue: "Pretendard-Medium"
        case ..<UIFont.Weight.bold.rawValue: "Pretendard-SemiBold"
        case ..<UIFont.Weight.black.rawValue: "Pretendard-ExtraBold"
        default: "Pretendard-Black"
        }
    }
}
