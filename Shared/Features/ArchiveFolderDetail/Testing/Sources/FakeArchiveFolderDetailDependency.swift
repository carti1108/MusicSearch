import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureArchiveFolderDetailInterface

@MainActor
public final class FakeArchiveFolderDetailDependency: ArchiveFolderDetailDependency {
    public let fetchFolderContentsUseCase: any FetchFolderContentsUseCase
    public let exportPlaylistUseCase: any ExportPlaylistUseCase
    public let checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase
    public let authorizeMusicUseCase: any AuthorizeMusicUseCase
    public let musicAppPreference: any MusicAppPreference

    public init(
        fetchFolderContentsUseCase: any FetchFolderContentsUseCase,
        exportPlaylistUseCase: any ExportPlaylistUseCase,
        checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase,
        authorizeMusicUseCase: any AuthorizeMusicUseCase,
        musicAppPreference: any MusicAppPreference
    ) {
        self.fetchFolderContentsUseCase = fetchFolderContentsUseCase
        self.exportPlaylistUseCase = exportPlaylistUseCase
        self.checkMusicAuthorizationUseCase = checkMusicAuthorizationUseCase
        self.authorizeMusicUseCase = authorizeMusicUseCase
        self.musicAppPreference = musicAppPreference
    }
}
