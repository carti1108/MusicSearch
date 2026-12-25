import RIBs
import SharedArchiveDomain
import SharedCommonDomain

@MainActor
public protocol ArchiveFolderDetailDependency: Dependency {
    var fetchFolderContentsUseCase: any FetchFolderContentsUseCase { get }
    var exportPlaylistUseCase: any ExportPlaylistUseCase { get }
    var checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase { get }
    var authorizeMusicUseCase: any AuthorizeMusicUseCase { get }
    var musicAppPreference: any MusicAppPreference { get }
}
