import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureSettingsInterface

@MainActor
public final class FakeSettingsDependency: SettingsDependency {
    public let musicAppPreference: any MusicAppPreference
    public let checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase
    public let authorizeMusicUseCase: any AuthorizeMusicUseCase
    public let disconnectMusicUseCase: any DisconnectMusicUseCase
    public let fetchMusicAccountNameUseCase: any FetchMusicAccountNameUseCase

    public init(
        musicAppPreference: any MusicAppPreference,
        checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase,
        authorizeMusicUseCase: any AuthorizeMusicUseCase,
        disconnectMusicUseCase: any DisconnectMusicUseCase,
        fetchMusicAccountNameUseCase: any FetchMusicAccountNameUseCase
    ) {
        self.musicAppPreference = musicAppPreference
        self.checkMusicAuthorizationUseCase = checkMusicAuthorizationUseCase
        self.authorizeMusicUseCase = authorizeMusicUseCase
        self.disconnectMusicUseCase = disconnectMusicUseCase
        self.fetchMusicAccountNameUseCase = fetchMusicAccountNameUseCase
    }
}
