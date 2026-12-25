import SharedCommonDomain

/// 고른 화면 모드를 기기에 남기고 앱에 바로 적용한다(SET-003).
@MainActor
public protocol SaveAppearanceModeUseCase {
    func execute(_ mode: AppearanceMode)
}

@MainActor
public final class SaveAppearanceModeUseCaseImpl: SaveAppearanceModeUseCase {
    private let preference: any AppearancePreference

    public init(preference: any AppearancePreference) {
        self.preference = preference
    }

    public func execute(_ mode: AppearanceMode) {
        preference.select(mode)
    }
}
