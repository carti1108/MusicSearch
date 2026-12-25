import Foundation
import IOSPlatform
import MSDomain
import SharedAppRoot
import SharedArchiveDomain
import SharedCommonDomain
import Testing

/// iOS 포트로 Shared 앱 환경을 만든다(#43).
@MainActor
final class IOSAppEnvironmentTests {
    @Test func 기존서비스를넘겼을때_환경을만들면_iOS포트로채우는지() throws {
        // given
        let container = try ArchiveModelContainer.make(inMemory: true)

        // when
        let environment = IOSAppEnvironment.make(
            modelContainer: container,
            backendBaseURL: URL(string: "http://localhost:8080")!,
            playlistExportService: NoopPlaylistExportService(),
            authService: NoopMusicAuthService(),
            musicAppPreferenceRepository: AppleMusicPreferenceRepository(),
            appearancePreference: AppearancePreferenceImpl(defaults: UserDefaults(suiteName: #function)!) { _ in },
            locale: Locale(identifier: "ko_KR")
        )

        // then
        #expect(environment.archiveRepository is ArchiveRepositoryImpl)
        #expect(environment.crateRepository is CrateRepositoryImpl)
        #expect(environment.backendTransport is HTTPTransportImpl)
        #expect(environment.iTunesTransport is HTTPTransportImpl)
        #expect(environment.deviceRegion == "KR")
        #expect(environment.musicAppPreference.selectedApp == SharedCommonDomain.MusicApp.appleMusic)
        #expect(environment.exportPlaylistUseCase is ExportPlaylistUseCaseImpl)
        #expect(!environment.checkMusicAuthorizationUseCase.execute())
        #expect(environment.musicRecognizer == nil)
    }
}

private struct AppleMusicPreferenceRepository: MusicAppPreferenceRepository {
    func current() -> MSDomain.MusicApp { .appleMusic }
    func save(_ app: MSDomain.MusicApp) {}
}

private struct NoopPlaylistExportService: PlaylistExportService {
    func getUserProfile(token: String) async throws -> String { "" }
    func getDisplayName(token: String) async throws -> String? { nil }
    func createPlaylist(userId: String, name: String, token: String) async throws -> String { "" }
    func searchTrack(title: String, artist: String, token: String) async throws -> String? { nil }
    func addItemsToPlaylist(playlistId: String, uris: [String], token: String) async throws {}
}

private struct NoopMusicAuthService: MusicAuthService {
    func getAccessToken() -> String? { nil }
    func getValidAccessToken() async throws -> String { "" }
    func authorize() async throws {}
    func disconnect() {}
}
