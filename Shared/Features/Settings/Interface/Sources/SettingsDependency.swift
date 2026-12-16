import RIBs
import SharedArchiveDomain
import SharedCommonDomain

@MainActor
public protocol SettingsDependency: Dependency {
    var musicAppPreference: any MusicAppPreference { get }
    var appearancePreference: any AppearancePreference { get }
    var checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase { get }
    var authorizeMusicUseCase: any AuthorizeMusicUseCase { get }
    var disconnectMusicUseCase: any DisconnectMusicUseCase { get }
    var fetchMusicAccountNameUseCase: any FetchMusicAccountNameUseCase { get }
}
