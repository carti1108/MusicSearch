import Foundation
import IOSPlatform
import MSDomain
import SharedArchiveDomain
import SharedCommonDomain
import Testing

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

    @Test func 애플뮤직을고르면_기존설정저장소에애플뮤직을저장하는지() {
        // given
        let repository = RecordingMusicAppPreferenceRepository()
        let preference = MusicAppPreferenceImpl(repository: repository)

        // when
        preference.select(.appleMusic)

        // then
        #expect(repository.saved == [.appleMusic])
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

    @Test func 연결을해제하면_기존인증서비스로토큰을지우는지() {
        // given / when
        SpotifyDisconnectMusicUseCaseImpl(authService: auth).execute()

        // then
        #expect(auth.disconnectCount == 1)
    }

    @Test func 토큰이있을때_닉네임을물으면_프로필표시이름을주는지() async throws {
        // given
        auth.token = "t"
        let profile = FakePlaylistExportService()
        profile.displayName = "carti"

        // when
        let name = try await SpotifyFetchMusicAccountNameUseCaseImpl(authService: auth, profileService: profile).execute()

        // then
        #expect(name == "carti")
    }

    @Test func 토큰이없을때_닉네임을물으면_오류를던지는지() async {
        // given
        let useCase = SpotifyFetchMusicAccountNameUseCaseImpl(authService: auth, profileService: FakePlaylistExportService())

        // when / then
        await #expect(throws: (any Error).self) { try await useCase.execute() }
    }
}

/// Spotify에 플레이리스트를 만들고 곡을 찾아 더한다(ARC-011). 묶음과 실패 집계 규칙은 Shared `ExportPlaylistUseCaseTests`가 본다.
@MainActor
final class SpotifyMusicPlaylistServiceImplTests {
    private let auth = FakeMusicAuthService()
    private let spotify = FakePlaylistExportService()

    private var service: SpotifyMusicPlaylistServiceImpl {
        SpotifyMusicPlaylistServiceImpl(playlistExportService: spotify, authService: auth)
    }

    @Test func 토큰이없을때_플레이리스트를만들면_요청하지않고인증오류를던지는지() async {
        // given
        auth.token = nil

        // when
        await #expect(throws: ExportError.unauthenticated) { try await service.createPlaylist(named: "P") }

        // then
        #expect(spotify.createdPlaylists.isEmpty)
    }

    @Test func 토큰이있을때_플레이리스트를만들면_내계정에만들고그ID를주는지() async throws {
        // given
        auth.token = "t"

        // when
        let id = try await service.createPlaylist(named: "P")

        // then
        #expect(id == "playlist")
        #expect(spotify.createdPlaylists == [.init(userID: "user", name: "P")])
    }

    @Test func 스포티파이가거절할때_플레이리스트를만들면_생성실패를던지는지() async {
        // given
        auth.token = "t"
        spotify.createFails = true

        // when / then
        await #expect(throws: ExportError.playlistCreationFailed) { try await service.createPlaylist(named: "P") }
    }

    @Test func 검색결과가있을때_곡을찾으면_그곡을주는지() async throws {
        // given
        auth.token = "t"
        spotify.searchResults = ["Alison": "spotify:track:found"]

        // when
        let trackID = try await service.findTrackID(title: "Alison", artist: "Slowdive")

        // then
        #expect(trackID == "spotify:track:found")
    }

    @Test func 검색결과가없을때_곡을찾으면_없음을주는지() async throws {
        // given
        auth.token = "t"

        // when
        let trackID = try await service.findTrackID(title: "Alison", artist: "Slowdive")

        // then
        #expect(trackID == nil)
    }

    @Test func 검색요청이실패할때_곡을찾으면_검색실패를던지는지() async {
        // given
        auth.token = "t"
        spotify.searchFails = true

        // when / then
        await #expect(throws: ExportError.searchFailed) {
            try await service.findTrackID(title: "Alison", artist: "Slowdive")
        }
    }

    @Test func 곡ID와검색으로찾은URI가섞여있을때_더하면_모두URI로보내는지() async throws {
        // given
        auth.token = "t"

        // when
        try await service.addTracks(["abc", "spotify:track:found"], toPlaylist: "playlist")

        // then
        #expect(spotify.addedURIs == [["spotify:track:abc", "spotify:track:found"]])
    }

    @Test func 곡추가요청이실패할때_더하면_알수없는오류를던지는지() async {
        // given
        auth.token = "t"
        spotify.addFails = true

        // when / then
        await #expect(throws: ExportError.unknown) { try await service.addTracks(["abc"], toPlaylist: "playlist") }
    }
}

private struct StubMusicAppPreferenceRepository: MusicAppPreferenceRepository {
    let app: MSDomain.MusicApp
    func current() -> MSDomain.MusicApp { app }
    func save(_ app: MSDomain.MusicApp) {}
}

private final class RecordingMusicAppPreferenceRepository: MusicAppPreferenceRepository, @unchecked Sendable {
    private(set) var saved: [MSDomain.MusicApp] = []
    func current() -> MSDomain.MusicApp { .spotify }
    func save(_ app: MSDomain.MusicApp) { saved.append(app) }
}

private struct TestError: Error {}

private final class FakeMusicAuthService: MusicAuthService, @unchecked Sendable {
    var token: String?
    private(set) var authorizeCount = 0
    private(set) var disconnectCount = 0

    func getAccessToken() -> String? { token }
    func getValidAccessToken() async throws -> String { try token.orThrow() }
    func authorize() async throws { authorizeCount += 1 }
    func disconnect() { disconnectCount += 1 }
}

private final class FakePlaylistExportService: PlaylistExportService, @unchecked Sendable {
    struct CreatedPlaylist: Equatable {
        let userID: String
        let name: String
    }

    var searchResults: [String: String] = [:]
    var createFails = false
    var searchFails = false
    var addFails = false
    var displayName: String?
    private(set) var createdPlaylists: [CreatedPlaylist] = []
    private(set) var addedURIs: [[String]] = []

    func getUserProfile(token: String) async throws -> String { "user" }

    func getDisplayName(token: String) async throws -> String? { displayName }

    func createPlaylist(userId: String, name: String, token: String) async throws -> String {
        if createFails { throw TestError() }
        createdPlaylists.append(CreatedPlaylist(userID: userId, name: name))
        return "playlist"
    }

    func searchTrack(title: String, artist: String, token: String) async throws -> String? {
        if searchFails { throw TestError() }
        return searchResults[title]
    }

    func addItemsToPlaylist(playlistId: String, uris: [String], token: String) async throws {
        if addFails { throw TestError() }
        addedURIs.append(uris)
    }
}

private extension Optional {
    func orThrow() throws -> Wrapped {
        guard let self else { throw TestError() }
        return self
    }
}
