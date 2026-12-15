/// 앨범 기록의 발매 형태(ARC-019). 저장 값은 `rawValue`이고, 이 셋이 아닌 예전 값은 비어 있는 것으로 읽는다.
public enum ReleaseType: String, CaseIterable, Hashable, Sendable {
    case single
    case ep
    case full

    private static let suffixes: [(suffix: String, type: ReleaseType)] = [(" - Single", .single), (" - EP", .ep)]
    private static let singleMaxTrackCount = 3
    private static let epMaxTrackCount = 6

    /// 이름 접미사를 먼저 보고, 없으면 수록곡 수로 정한다. 둘 다 없으면 nil.
    public static func estimated(albumTitle: String, trackCount: Int?) -> ReleaseType? {
        if let match = suffixes.first(where: { albumTitle.hasSuffix($0.suffix) }) { return match.type }
        guard let trackCount, trackCount > 0 else { return nil }
        if trackCount <= singleMaxTrackCount { return .single }
        if trackCount <= epMaxTrackCount { return .ep }
        return .full
    }

    /// 앨범 이름 끝의 ` - Single`, ` - EP`를 뗀다.
    public static func removingSuffix(from albumTitle: String) -> String {
        guard let match = suffixes.first(where: { albumTitle.hasSuffix($0.suffix) }) else { return albumTitle }
        return String(albumTitle.dropLast(match.suffix.count))
    }
}

extension ArchiveItem {
    /// 앨범 기록의 발매 형태. 곡 기록이거나 예전 값이면 nil.
    public var releaseType: ReleaseType? {
        guard kind == .album, let albumType else { return nil }
        return ReleaseType(rawValue: albumType)
    }
}
