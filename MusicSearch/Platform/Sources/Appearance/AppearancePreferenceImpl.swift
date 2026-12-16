import Foundation
import SharedCommonDomain
import UIKit

/// 화면 모드를 UserDefaults에 저장하고 고르는 즉시 창에 적용한다(SET-003). 모르는 값은 시스템 설정으로 본다.
@MainActor
public final class AppearancePreferenceImpl: AppearancePreference {
    public static let storageKey = "settings.appearanceMode"

    private let defaults: UserDefaults
    private let apply: @MainActor (UIUserInterfaceStyle) -> Void

    /// `apply`는 창의 `overrideUserInterfaceStyle`을 바꾼다.
    public init(defaults: UserDefaults = .standard, apply: @escaping @MainActor (UIUserInterfaceStyle) -> Void) {
        self.defaults = defaults
        self.apply = apply
    }

    public var mode: AppearanceMode {
        defaults.string(forKey: Self.storageKey).flatMap(AppearanceMode.init(rawValue:)) ?? .system
    }

    public func select(_ mode: AppearanceMode) {
        defaults.set(mode.rawValue, forKey: Self.storageKey)
        apply(Self.interfaceStyle(for: mode))
    }

    public static func interfaceStyle(for mode: AppearanceMode) -> UIUserInterfaceStyle {
        switch mode {
        case .system: .unspecified
        case .light: .light
        case .dark: .dark
        }
    }
}
