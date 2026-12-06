import SharedArchiveDomain

/// 진행 상황을 테스트가 직접 흘려보내는 내보내기 대역.
@MainActor
public final class FakeExportPlaylistUseCase: ExportPlaylistUseCase {
    public struct Request: Equatable, Sendable {
        public let itemIDs: [ArchiveItemID]
        public let playlistName: String

        public init(itemIDs: [ArchiveItemID], playlistName: String) {
            self.itemIDs = itemIDs
            self.playlistName = playlistName
        }
    }

    public private(set) var requests: [Request] = []
    /// 읽는 쪽이 스트림을 그만뒀는지(취소 포함).
    public private(set) var isTerminated = false
    private var continuation: AsyncStream<ExportProgress>.Continuation?

    public init() {}

    public func execute(items: [ArchiveItem], playlistName: String) -> AsyncStream<ExportProgress> {
        requests.append(Request(itemIDs: items.map(\.id), playlistName: playlistName))
        let (stream, continuation) = AsyncStream.makeStream(of: ExportProgress.self)
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor in self?.isTerminated = true }
        }
        self.continuation = continuation
        return stream
    }

    public func send(_ progress: ExportProgress) {
        continuation?.yield(progress)
    }
}
