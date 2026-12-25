import SharedCommonDomain

/// 사용자가 고른 음악 앱을 읽는다(SET-002).
@MainActor
public protocol FetchSelectedMusicAppUseCase {
    func execute() -> MusicApp
}

@MainActor
public final class FetchSelectedMusicAppUseCaseImpl: FetchSelectedMusicAppUseCase {
    private let preference: any MusicAppPreference

    public init(preference: any MusicAppPreference) {
        self.preference = preference
    }

    public func execute() -> MusicApp {
        preference.selectedApp
    }
}
