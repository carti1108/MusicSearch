import RIBs
import SharedArchiveDomain

@MainActor
public protocol SettingsDependency: Dependency {
    var fetchSelectedMusicAppUseCase: any FetchSelectedMusicAppUseCase { get }
    var saveSelectedMusicAppUseCase: any SaveSelectedMusicAppUseCase { get }
    var fetchAppearanceModeUseCase: any FetchAppearanceModeUseCase { get }
    var saveAppearanceModeUseCase: any SaveAppearanceModeUseCase { get }
    var checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase { get }
    var authorizeMusicUseCase: any AuthorizeMusicUseCase { get }
    var disconnectMusicUseCase: any DisconnectMusicUseCase { get }
    var fetchMusicAccountNameUseCase: any FetchMusicAccountNameUseCase { get }
}
