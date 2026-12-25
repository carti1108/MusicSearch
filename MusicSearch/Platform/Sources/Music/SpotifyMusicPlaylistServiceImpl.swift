import MSDomain
import OSLog
import SharedArchiveDomain

/// Spotify에 플레이리스트를 만들고 곡을 찾아 더한다(ARC-011). 기존 Spotify 서비스의 실패를 `ExportError`로 바꾸고 원인은 로그에 남긴다.
@MainActor
public final class SpotifyMusicPlaylistServiceImpl: MusicPlaylistService {
    private static let uriPrefix = "spotify:track:"

    private let playlistExportService: any PlaylistExportService
    private let authService: any MusicAuthService
    private let logger = Logger(subsystem: "MusicSearch", category: "SpotifyMusicPlaylistService")

    public init(playlistExportService: any PlaylistExportService, authService: any MusicAuthService) {
        self.playlistExportService = playlistExportService
        self.authService = authService
    }

    public func createPlaylist(named name: String) async throws(ExportError) -> String {
        let token = try accessToken()
        do {
            let userID = try await playlistExportService.getUserProfile(token: token)
            return try await playlistExportService.createPlaylist(userId: userID, name: name, token: token)
        } catch {
            logger.error("플레이리스트 생성 실패: \(error.localizedDescription)")
            throw .playlistCreationFailed
        }
    }

    public func findTrackID(title: String, artist: String) async throws(ExportError) -> String? {
        let token = try accessToken()
        do {
            return try await playlistExportService.searchTrack(title: title, artist: artist, token: token)
        } catch {
            logger.error("Spotify 곡 검색 실패(\(title)): \(error.localizedDescription)")
            throw .searchFailed
        }
    }

    /// 기록에 저장된 값은 곡 ID, 검색으로 찾은 값은 URI다. Spotify는 URI만 받는다.
    public func addTracks(_ trackIDs: [String], toPlaylist playlistID: String) async throws(ExportError) {
        let token = try accessToken()
        let uris = trackIDs.map { $0.hasPrefix(Self.uriPrefix) ? $0 : Self.uriPrefix + $0 }
        do {
            try await playlistExportService.addItemsToPlaylist(playlistId: playlistID, uris: uris, token: token)
        } catch {
            logger.error("곡 묶음 추가 실패(\(uris.count)곡): \(error.localizedDescription)")
            throw .unknown
        }
    }

    private func accessToken() throws(ExportError) -> String {
        guard let token = authService.getAccessToken() else { throw .unauthenticated }
        return token
    }
}
