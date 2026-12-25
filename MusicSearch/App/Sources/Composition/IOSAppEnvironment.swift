import Foundation
import IOSPlatform
import MSDomain
import SharedAppRoot
import SharedCommonDomain
import SwiftData

/// iOS 포트로 Shared 앱 환경(`AppEnvironment`)을 채운다. 앱 진입점이 한 번 부른다(#43).
/// Spotify·음악 앱 선택은 기존 앱 서비스를 받아 어댑터로 감싼다.
@MainActor
enum IOSAppEnvironment {
    static let iTunesBaseURL = URL(string: "https://itunes.apple.com")!

    static func make(
        modelContainer: ModelContainer,
        backendBaseURL: URL,
        playlistExportService: any PlaylistExportService,
        authService: any MusicAuthService,
        musicAppPreferenceRepository: any MusicAppPreferenceRepository,
        appearancePreference: any AppearancePreference,
        session: URLSession = .shared,
        locale: Locale = .current
    ) -> AppEnvironment {
        let check = CheckMusicAuthorizationUseCaseImpl(authService: authService)
        return AppEnvironment(
            archiveLocalDataSource: ArchiveLocalDataSourceImpl(modelContainer: modelContainer),
            crateLocalDataSource: CrateLocalDataSourceImpl(modelContainer: modelContainer),
            backendTransport: HTTPTransportImpl(baseURL: backendBaseURL, session: session),
            iTunesTransport: HTTPTransportImpl(baseURL: iTunesBaseURL, session: session),
            deviceRegion: DeviceRegion.code(of: locale),
            genreMapCache: GenreMapCacheImpl(),
            bundledGenreMapNodes: BundledGenreMap.nodes(),
            musicAppPreference: MusicAppPreferenceImpl(repository: musicAppPreferenceRepository),
            appearancePreference: appearancePreference,
            archiveDisplayPreference: ArchiveDisplayPreferenceImpl(),
            checklistPreference: ChecklistPreferenceImpl(),
            archiveCalendar: ArchiveCalendarImpl(),
            archiveItemIDGenerator: ArchiveItemIDGeneratorImpl(),
            musicPlaylistService: SpotifyMusicPlaylistServiceImpl(playlistExportService: playlistExportService, authService: authService),
            checkMusicAuthorizationUseCase: check,
            authorizeMusicUseCase: SpotifyAuthorizeMusicUseCaseImpl(authService: authService),
            disconnectMusicUseCase: SpotifyDisconnectMusicUseCaseImpl(authService: authService),
            fetchMusicAccountNameUseCase: SpotifyFetchMusicAccountNameUseCaseImpl(
                authService: authService, profileService: playlistExportService
            ),
            audioPreviewPlayer: AudioPreviewPlayerImpl(),
            // ShazamKit 인식기(#115)를 여기에 넣으면 검색 화면에 인식 버튼이 나온다(SRC-013-B).
            musicRecognizer: nil
        )
    }
}
