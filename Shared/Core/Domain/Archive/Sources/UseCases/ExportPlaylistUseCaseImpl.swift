/// 음악 앱의 곡 ID가 있으면 그대로 쓰고, 없으면 제목·아티스트로 찾는다(ARC-011).
/// 100곡마다 플레이리스트에 더하고, 더하지 못한 묶음은 실패로 센 뒤 다음 묶음을 이어서 보낸다(ARC-012).
/// 스트림을 끝까지 읽지 않고 그만두면 작업을 취소한다(ARC-013).
@MainActor
public final class ExportPlaylistUseCaseImpl: ExportPlaylistUseCase {
    private static let batchSize = 100
    /// `ArchiveItem.platformIDs`에서 내보낼 음악 앱의 곡 ID를 찾는 키. 플레이리스트를 만드는 음악 앱은 Spotify 하나다(ARC-011).
    private static let trackIDKey = "spotify"

    private struct PendingTrack {
        let itemID: ArchiveItemID
        let trackID: String
    }

    private let playlistService: any MusicPlaylistService

    public init(playlistService: any MusicPlaylistService) {
        self.playlistService = playlistService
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
        guard !Task.isCancelled else { return }
        let playlistID: String
        do {
            playlistID = try await playlistService.createPlaylist(named: playlistName)
        } catch {
            continuation.yield(ExportProgress(totalCount: items.count, currentCount: 0, isComplete: true, fatalError: error))
            return
        }

        var failures: [ExportFailure] = []
        var pending: [PendingTrack] = []
        for (index, item) in items.enumerated() {
            guard !Task.isCancelled else { return }
            do {
                pending.append(PendingTrack(itemID: item.id, trackID: try await trackID(for: item)))
            } catch {
                failures.append(ExportFailure(itemID: item.id, error: error))
            }
            continuation.yield(ExportProgress(totalCount: items.count, currentCount: index + 1, failures: failures))
            if pending.count == Self.batchSize {
                failures += await add(pending, toPlaylist: playlistID)
                pending = []
            }
        }
        guard !Task.isCancelled else { return }
        if !pending.isEmpty {
            failures += await add(pending, toPlaylist: playlistID)
        }
        continuation.yield(ExportProgress(
            totalCount: items.count, currentCount: items.count, failures: failures, isComplete: true
        ))
    }

    private func trackID(for item: ArchiveItem) async throws(ExportError) -> String {
        if let trackID = item.platformIDs[Self.trackIDKey] { return trackID }
        guard let trackID = try await playlistService.findTrackID(title: item.title, artist: item.artist) else {
            throw .trackNotFound
        }
        return trackID
    }

    /// 묶음을 플레이리스트에 더한다. 더하지 못하면 묶음의 모든 곡을 실패로 돌려준다.
    private func add(_ batch: [PendingTrack], toPlaylist playlistID: String) async -> [ExportFailure] {
        do {
            try await playlistService.addTracks(batch.map(\.trackID), toPlaylist: playlistID)
            return []
        } catch {
            return batch.map { ExportFailure(itemID: $0.itemID, error: error) }
        }
    }
}
