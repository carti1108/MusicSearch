/// 같은 기록을 가리는 열쇠(ARC-003-A). 종류 + 제목 + 아티스트, 곡은 앨범 이름까지. 대소문자와 공백을 무시한다.
public struct ArchiveRecordKey: Hashable, Sendable {
    public let kind: ArchiveKind
    public let title: String
    public let artist: String
    /// 곡만 쓴다. 앨범 이름이 없으면 빈 문자열이라 앨범 이름 없는 곡끼리만 같다.
    public let albumTitle: String

    public init(kind: ArchiveKind, title: String, artist: String, albumTitle: String? = nil) {
        self.kind = kind
        self.title = Self.normalized(kind == .album ? ReleaseType.removingSuffix(from: title) : title)
        self.artist = Self.normalized(artist)
        self.albumTitle = kind == .album ? "" : Self.normalized(ReleaseType.removingSuffix(from: albumTitle ?? ""))
    }

    public init(item: ArchiveItem) {
        self.init(kind: item.kind, title: item.title, artist: item.artist, albumTitle: item.albumTitle)
    }

    private static func normalized(_ text: String) -> String {
        text.lowercased().filter { !$0.isWhitespace }
    }
}

/// 저장된 기록을 같은 기록 열쇠로 찾는다(ARC-003).
public struct ArchiveRecordIndex: Sendable {
    private let itemsByKey: [ArchiveRecordKey: [ArchiveItem]]

    public init(items: [ArchiveItem]) {
        itemsByKey = Dictionary(grouping: items, by: ArchiveRecordKey.init(item:))
    }

    /// 같은 기록. 여럿이면 들은 날이 가장 최근인 기록, 같으면 먼저 찾은 것(ARC-003-E).
    /// - Parameter excluding: 수정 중인 기록 자신은 중복이 아니므로 뺀다.
    public func existing(_ key: ArchiveRecordKey, excluding: ArchiveItemID? = nil) -> ArchiveItem? {
        let candidates = (itemsByKey[key] ?? []).filter { $0.id != excluding }
        return candidates.reduce(nil) { latest, item in
            guard let latest else { return item }
            return item.listenDate > latest.listenDate ? item : latest
        }
    }
}
