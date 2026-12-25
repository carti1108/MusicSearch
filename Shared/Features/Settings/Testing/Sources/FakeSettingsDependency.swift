import SharedArchiveDomain
import SharedFeatureSettingsInterface

@MainActor
public final class FakeSettingsDependency: SettingsDependency {
    public let fetchSelectedMusicAppUseCase: any FetchSelectedMusicAppUseCase
    public let saveSelectedMusicAppUseCase: any SaveSelectedMusicAppUseCase
    public let fetchAppearanceModeUseCase: any FetchAppearanceModeUseCase
    public let saveAppearanceModeUseCase: any SaveAppearanceModeUseCase
    public let checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase
    public let authorizeMusicUseCase: any AuthorizeMusicUseCase
    public let disconnectMusicUseCase: any DisconnectMusicUseCase
    public let fetchMusicAccountNameUseCase: any FetchMusicAccountNameUseCase

    public init(
        fetchSelectedMusicAppUseCase: any FetchSelectedMusicAppUseCase,
        saveSelectedMusicAppUseCase: any SaveSelectedMusicAppUseCase,
        fetchAppearanceModeUseCase: any FetchAppearanceModeUseCase,
        saveAppearanceModeUseCase: any SaveAppearanceModeUseCase,
        checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase,
        authorizeMusicUseCase: any AuthorizeMusicUseCase,
        disconnectMusicUseCase: any DisconnectMusicUseCase,
        fetchMusicAccountNameUseCase: any FetchMusicAccountNameUseCase
    ) {
        self.fetchSelectedMusicAppUseCase = fetchSelectedMusicAppUseCase
        self.saveSelectedMusicAppUseCase = saveSelectedMusicAppUseCase
        self.fetchAppearanceModeUseCase = fetchAppearanceModeUseCase
        self.saveAppearanceModeUseCase = saveAppearanceModeUseCase
        self.checkMusicAuthorizationUseCase = checkMusicAuthorizationUseCase
        self.authorizeMusicUseCase = authorizeMusicUseCase
        self.disconnectMusicUseCase = disconnectMusicUseCase
        self.fetchMusicAccountNameUseCase = fetchMusicAccountNameUseCase
    }
}
