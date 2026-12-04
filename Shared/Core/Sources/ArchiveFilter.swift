/// 아카이브 목록 필터(ARC-019): 전체 / 앨범 / 곡 / ★ 기준점.
public enum ArchiveFilter: Hashable, Sendable, CaseIterable {
    case all
    case album
    case track
    case anchor

    public func matches(_ item: ArchiveItem) -> Bool {
        switch self {
        case .all: true
        case .album: item.kind == .album
        case .track: item.kind == .track
        case .anchor: item.isAnchor
        }
    }
}

extension Array where Element == ArchiveItem {
    public func filtered(by filter: ArchiveFilter) -> [ArchiveItem] {
        self.filter(filter.matches)
    }
}
