import Foundation
import IOSPlatform
import MSDomain
import SharedArchiveDomain
import SharedCommonDomain
import Testing

private func item(_ id: String, spotify: String? = nil) -> ArchiveItem {
    ArchiveItem(
        id: ArchiveItemID(id), kind: .track, title: "T-\(id)", artist: "A", rating: 3,
        listenDate: Timestamp(secondsSince1970: 0), platformIDs: spotify.map { ["spotify": $0] } ?? [:]
    )
}

private func collect(_ stream: AsyncStream<ExportProgress>) async -> [ExportProgress] {
    var result: [ExportProgress] = []
    for await progress in stream { result.append(progress) }
    return result
}

/// 사용자가 고른 음악 앱(SET-002)을 기존 설정 저장소에서 읽는다.
@MainActor
final class MusicAppPreferenceImplTests {
    @Test func 애플뮤직을골랐을때_선택앱은_애플뮤직인지() {
        // given
        let preference = MusicAppPreferenceImpl(repository: StubMusicAppPreferenceRepository(app: .appleMusic))

        // when / then
        #expect(preference.selectedApp == .appleMusic)
    }

    @Test func 스포티파이를골랐을때_선택앱은_스포티파이인지() {
        // given
        let preference = MusicAppPreferenceImpl(repository: StubMusicAppPreferenceRepository(app: .spotify))

        // when / then
        #expect(preference.selectedApp == .spotify)
    }
}

/// Spotify 계정 연결 확인·로그인(ARC-011).
@MainActor
final class MusicAuthorizationTests {
    private let auth = FakeMusicAuthService()

    @Test func 토큰이있을때_연결여부는_참인지() {
        // given
        auth.token = "t"

        // when / then
        #expect(CheckMusicAuthorizationUseCaseImpl(authService: auth).execute())
    }

    @Test func 토큰이없을때_연결여부는_거짓인지() {
        #expect(!CheckMusicAuthorizationUseCaseImpl(authService: auth).execute())
    }

    @Test func 로그인하면_기존인증서비스로로그인하는지() async throws {
        // given / when
        try await SpotifyAuthorizeMusicUseCaseImpl(authService: auth).execute()

        // then
        #expect(auth.authorizeCount == 1)
    }
}

/// Spotify 플레이리스트 내보내기(ARC-011~014).
@MainActor
final class ExportPlaylistUseCaseImplTests {
    private let auth = FakeMusicAuthService()
    private let service = FakePlaylistExportService()

    private var useCase: ExportPlaylistUseCaseImpl {
        ExportPlaylistUseCaseImpl(playlistExportService: service, authService: auth)
    }

    @Test func 토큰이없을때_내보내면_인증오류로끝나는지() async {
        // given / when
        let progress = await collect(useCase.execute(items: [item("a")], playlistName: "P"))

        // then
        #expect(progress == [ExportProgress(totalCount: 1, currentCount: 0, isComplete: true, fatalError: .unauthenticated)])
        #expect(service.createdPlaylists.isEmpty)
    }

    @Test func 토큰이있을때_내보내면_스포티파이ID는그대로쓰고없으면검색해추가하는지() async {
        // given
        auth.token = "t"
        service.searchResults = ["T-b": "spotify:track:found"]

        // when
        let progress = await collect(useCase.execute(items: [item("a", spotify: "abc"), item("b")], playlistName: "P"))

        // then
        #expect(service.createdPlaylists == ["P"])
        #expect(service.addedURIs == [["spotify:track:abc", "spotify:track:found"]])
        #expect(progress.last == ExportProgress(totalCount: 2, currentCount: 2, isComplete: true))
    }

    @Test func 검색결과가없을때_내보내면_그항목을실패로세는지() async {
        // given
        auth.token = "t"

        // when
        let progress = await collect(useCase.execute(items: [item("b")], playlistName: "P"))

        // then
        #expect(progress.last == ExportProgress(
            totalCount: 1, currentCount: 1,
            failures: [ExportFailure(itemID: ArchiveItemID("b"), error: .trackNotFound)], isComplete: true
        ))
    }

    @Test func 플레이리스트생성이실패할때_내보내면_생성실패로끝나는지() async {
        // given
        auth.token = "t"
        service.createFails = true

        // when
        let progress = await collect(useCase.execute(items: [item("a", spotify: "abc")], playlistName: "P"))

        // then
        #expect(progress.last == ExportProgress(totalCount: 1, currentCount: 0, isComplete: true, fatalError: .playlistCreationFailed))
    }
}

private struct StubMusicAppPreferenceRepository: MusicAppPreferenceRepository {
    let app: MSDomain.MusicApp
    func current() -> MSDomain.MusicApp { app }
    func save(_ app: MSDomain.MusicApp) {}
}

private struct TestError: Error {}

private final class FakeMusicAuthService: MusicAuthService, @unchecked Sendable {
    var token: String?
    private(set) var authorizeCount = 0

    func getAccessToken() -> String? { token }
    func getValidAccessToken() async throws -> String { try token.orThrow() }
    func getClientCredentialsToken() async throws -> String { "" }
    func authorize() async throws { authorizeCount += 1 }
    func disconnect() {}
    func fetchUserProfile() async throws -> (name: String, imageURL: URL?) { ("", nil) }
}

private final class FakePlaylistExportService: PlaylistExportService, @unchecked Sendable {
    var searchResults: [String: String] = [:]
    var createFails = false
    private(set) var createdPlaylists: [String] = []
    private(set) var addedURIs: [[String]] = []

    func getUserProfile(token: String) async throws -> String { "user" }

    func createPlaylist(userId: String, name: String, token: String) async throws -> String {
        if createFails { throw TestError() }
        createdPlaylists.append(name)
        return "playlist"
    }

    func searchTrack(title: String, artist: String, token: String) async throws -> String? { searchResults[title] }

    func addItemsToPlaylist(playlistId: String, uris: [String], token: String) async throws { addedURIs.append(uris) }
}

private extension Optional {
    func orThrow() throws -> Wrapped {
        guard let self else { throw TestError() }
        return self
    }
}
