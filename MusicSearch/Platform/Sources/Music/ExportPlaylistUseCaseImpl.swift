import MSDomain
import OSLog
import SharedArchiveDomain

/// Spotify 플레이리스트 내보내기(ARC-011~014). 기존 앱 내보내기와 같은 순서로 동작한다.
/// Spotify ID가 있으면 그대로 쓰고, 없으면 제목·아티스트로 검색한다. 100곡마다 플레이리스트에 더한다.
/// 스트림을 끝까지 읽지 않고 그만두면 작업을 취소한다(ARC-013).
@MainActor
public final class ExportPlaylistUseCaseImpl: ExportPlaylistUseCase {
    private static let batchSize = 100
    private static let uriPrefix = "spotify:track:"

    private let playlistExportService: any PlaylistExportService
    private let authService: any MusicAuthService
    private let logger = Logger(subsystem: "MusicSearch", category: "ExportPlaylistUseCase")

    public init(playlistExportService: any PlaylistExportService, authService: any MusicAuthService) {
        self.playlistExportService = playlistExportService
        self.authService = authService
    }

    public func execute(items: [ArchiveItem], playlistName: String) -> AsyncStream<ExportProgress> {
        let (stream, continuation) = AsyncStream.makeStream(of: ExportProgress.self)
        let task = Task {
            await export(items: items, playlistName: playlistName, to: continuation)
            continuation.finish()
        }
        continuation.onTermination = { _ in task.cancel() }
        return stream
    }

    private func export(
        items: [ArchiveItem],
        playlistName: String,
        to continuation: AsyncStream<ExportProgress>.Continuation
    ) async {
        let total = items.count
        guard let token = authService.getAccessToken() else {
            continuation.yield(ExportProgress(totalCount: total, currentCount: 0, isComplete: true, fatalError: .unauthenticated))
            return
        }

        var current = 0
        var failures: [ExportFailure] = []
        do {
            try Task.checkCancellation()
            let userID = try await playlistExportService.getUserProfile(token: token)
            let playlistID = try await playlistExportService.createPlaylist(userId: userID, name: playlistName, token: token)
            var pending: [String] = []
            for item in items {
                try Task.checkCancellation()
                switch await uri(for: item, token: token) {
                case let .success(uri): pending.append(uri)
                case let .failure(error): failures.append(ExportFailure(itemID: item.id, error: error))
                }
                current += 1
                continuation.yield(ExportProgress(totalCount: total, currentCount: current, failures: failures))
                if pending.count >= Self.batchSize {
                    try await playlistExportService.addItemsToPlaylist(playlistId: playlistID, uris: pending, token: token)
                    pending.removeAll()
                }
            }
            if !pending.isEmpty {
                try Task.checkCancellation()
                try await playlistExportService.addItemsToPlaylist(playlistId: playlistID, uris: pending, token: token)
            }
            continuation.yield(ExportProgress(totalCount: total, currentCount: current, failures: failures, isComplete: true))
        } catch is CancellationError {
            return
        } catch {
            logger.error("플레이리스트 생성 또는 곡 추가 실패: \(error.localizedDescription)")
            continuation.yield(ExportProgress(
                totalCount: total, currentCount: current, failures: failures, isComplete: true, fatalError: .playlistCreationFailed
            ))
        }
    }

    private func uri(for item: ArchiveItem, token: String) async -> Result<String, ExportError> {
        if let spotifyID = item.platformIDs["spotify"] {
            return .success(spotifyID.hasPrefix(Self.uriPrefix) ? spotifyID : Self.uriPrefix + spotifyID)
        }
        do {
            guard let uri = try await playlistExportService.searchTrack(title: item.title, artist: item.artist, token: token) else {
                return .failure(.trackNotFound)
            }
            return .success(uri)
        } catch {
            logger.error("Spotify 곡 검색 실패: \(item.title)")
            return .failure(.searchFailed)
        }
    }
}
