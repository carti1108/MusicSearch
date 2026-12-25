import SharedCommonDomain

/// 사용자가 고른 화면 모드를 읽는다(SET-003).
@MainActor
public protocol FetchAppearanceModeUseCase {
    func execute() -> AppearanceMode
}

@MainActor
public final class FetchAppearanceModeUseCaseImpl: FetchAppearanceModeUseCase {
    private let preference: any AppearancePreference

    public init(preference: any AppearancePreference) {
        self.preference = preference
    }

    public func execute() -> AppearanceMode {
        preference.mode
    }
}
