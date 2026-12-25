import SharedCommonDomain

/// 고른 음악 앱을 기기에 남긴다(SET-002).
@MainActor
public protocol SaveSelectedMusicAppUseCase {
    func execute(_ app: MusicApp)
}

@MainActor
public final class SaveSelectedMusicAppUseCaseImpl: SaveSelectedMusicAppUseCase {
    private let preference: any MusicAppPreference

    public init(preference: any MusicAppPreference) {
        self.preference = preference
    }

    public func execute(_ app: MusicApp) {
        preference.select(app)
    }
}
