import SharedArchiveDomain

/// 만든 플레이리스트와 더한 묶음을 기억하는 가짜 음악 앱.
@MainActor
public final class FakeMusicPlaylistService: MusicPlaylistService {
    /// 플레이리스트 만들기가 던질 오류.
    public var createError: ExportError?
    /// 제목별 검색 결과. 없는 제목은 찾지 못한 것으로 본다.
    public var searchResults: [String: String] = [:]
    public var failingSearchTitles: Set<String> = []
    /// 실패시킬 곡 추가 호출의 순번(0부터).
    public var failingAddCalls: Set<Int> = []
    /// 참이면 곡 추가를 `releaseAdds()`까지 멈춰 둔다.
    public var holdsAdds = false

    public private(set) var createdPlaylistNames: [String] = []
    public private(set) var searchedTitles: [String] = []
    /// 더하는 데 성공한 묶음.
    public private(set) var addedBatches: [[String]] = []

    private var addCallCount = 0
    private var heldAdds: [CheckedContinuation<Void, Never>] = []

    public init() {}

    public func createPlaylist(named name: String) async throws(ExportError) -> String {
        if let createError { throw createError }
        createdPlaylistNames.append(name)
        return Self.playlistID(at: createdPlaylistNames.count - 1)
    }

    public func findTrackID(title: String, artist: String) async throws(ExportError) -> String? {
        searchedTitles.append(title)
        if failingSearchTitles.contains(title) { throw .searchFailed }
        return searchResults[title]
    }

    /// 만든 적 없는 플레이리스트에 더하면 실패한다.
    public func addTracks(_ trackIDs: [String], toPlaylist playlistID: String) async throws(ExportError) {
        if holdsAdds { await withCheckedContinuation { heldAdds.append($0) } }
        defer { addCallCount += 1 }
        let isKnown = createdPlaylistNames.indices.contains { Self.playlistID(at: $0) == playlistID }
        guard isKnown, !failingAddCalls.contains(addCallCount) else { throw .unknown }
        addedBatches.append(trackIDs)
    }

    /// 멈춰 둔 곡 추가를 이어서 하고, 다음 추가부터는 멈추지 않는다.
    public func releaseAdds() {
        holdsAdds = false
        let continuations = heldAdds
        heldAdds = []
        continuations.forEach { $0.resume() }
    }

    private static func playlistID(at index: Int) -> String { "playlist-\(index)" }
}
