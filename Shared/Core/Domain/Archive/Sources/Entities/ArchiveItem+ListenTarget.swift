import SharedCommonDomain

/// 기록을 고른 음악 앱으로 열 대상(ARC-023). 앨범 기록은 앨범 화면, 곡 기록은 곡 화면으로 간다.
extension ArchiveItem {
    public var listenTarget: ListenTarget {
        ListenTarget(kind: kind.listenKind, title: title, artist: artist, platformIDs: platformIDs)
    }
}

extension ArchiveItemDraft {
    public var listenTarget: ListenTarget {
        ListenTarget(kind: kind.listenKind, title: title, artist: artist, platformIDs: platformIDs)
    }
}

private extension ArchiveKind {
    var listenKind: ListenTarget.Kind {
        switch self {
        case .track: .song
        case .album: .album
        }
    }
}
