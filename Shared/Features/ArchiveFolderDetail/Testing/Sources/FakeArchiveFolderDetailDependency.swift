import SharedArchiveDomain
import SharedFeatureArchiveFolderDetailInterface

@MainActor
public final class FakeArchiveFolderDetailDependency: ArchiveFolderDetailDependency {
    public let fetchFolderContentsUseCase: any FetchFolderContentsUseCase
    public let exportPlaylistUseCase: any ExportPlaylistUseCase
    public let checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase
    public let authorizeMusicUseCase: any AuthorizeMusicUseCase

    public init(
        fetchFolderContentsUseCase: any FetchFolderContentsUseCase,
        exportPlaylistUseCase: any ExportPlaylistUseCase,
        checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase,
        authorizeMusicUseCase: any AuthorizeMusicUseCase
    ) {
        self.fetchFolderContentsUseCase = fetchFolderContentsUseCase
        self.exportPlaylistUseCase = exportPlaylistUseCase
        self.checkMusicAuthorizationUseCase = checkMusicAuthorizationUseCase
        self.authorizeMusicUseCase = authorizeMusicUseCase
    }
}
