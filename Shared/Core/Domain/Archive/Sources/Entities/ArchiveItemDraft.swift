import SharedCommonDomain

/// 기록 화면에서 편집 중인 값(ARC-001, ARC-002, ARC-004, ARC-019, DIG-007).
/// 수정할 때 화면이 다루지 않는 값(태그, 연결 앨범, 플랫폼 ID, 커버)은 그대로 들고 있다가 저장한다.
public struct ArchiveItemDraft: Equatable, Sendable {
    public static let defaultRating = 3.0
    public static let memoLimit = 500
    /// 샘플 원곡의 아티스트와 곡 제목 각각의 글자 수 제한(DIG-007-F).
    public static let sampleSourceLimit = 100
    public static let ratingRange = 0.0...5.0
    public static let ratingStep = 0.5

    /// 수정 중인 항목의 ID. 새 기록이면 nil.
    public let editingID: ArchiveItemID?
    public var kind: ArchiveKind
    public var title: String
    public var artist: String
    public var genreIDs: [String]
    public var tags: [String]
    public private(set) var rating: Double
    public var memo: String
    public var listenDate: Timestamp
    public var releaseDate: CivilDate?
    public var albumID: ArchiveItemID?
    public var highlightTrackTitles: [String]
    public var platformIDs: [String: String]
    public var artworkURL: String?
    public var coverImage: [UInt8]?
    public var label: String
    public var albumTitle: String?
    public var distributor: String?
    /// 앨범일 때만 저장한다(ARC-019). 기본값은 없다(ARC-002).
    public var releaseType: ReleaseType?
    /// 켠 체크 항목(ARC-022). 새 기록은 비어 있다(ARC-002).
    public var checkIDs: Set<ChecklistItemID>
    /// 샘플 원곡 두 칸(DIG-007). 선택 입력이라 비어 있을 수 있다.
    public var sampleArtist: String
    public var sampleTitle: String
    /// 앱이 남긴 값이라 화면은 읽기만 한다(DIG-005-E).
    public private(set) var discoveryPath: DiscoveryPath?

    /// 새 기록. ARC-002 기본값으로 채운다.
    public static func new(listenDate: Timestamp) -> ArchiveItemDraft {
        ArchiveItemDraft(editingID: nil, kind: .track, listenDate: listenDate)
    }

    /// 저장된 항목을 고친다. ID와 플랫폼 ID는 바꾸지 않는다(ARC-004).
    public init(editing item: ArchiveItem, calendar: any ArchiveCalendar) {
        self.init(editingID: item.id, kind: item.kind, listenDate: item.listenDate)
        title = item.title
        artist = item.artist
        genreIDs = item.genreIDs
        tags = item.tags
        rating = item.rating
        memo = item.memo ?? ""
        releaseDate = item.releaseDate.map(calendar.civilDate(of:))
        albumID = item.albumID
        highlightTrackTitles = item.highlightTrackTitles
        platformIDs = item.platformIDs
        artworkURL = item.artworkURL
        coverImage = item.coverImage
        label = item.label
        albumTitle = item.albumTitle
        distributor = item.distributor
        releaseType = item.releaseType
        checkIDs = item.checkIDs
        sampleArtist = item.sampleSource?.artist ?? ""
        sampleTitle = item.sampleSource?.title ?? ""
        discoveryPath = item.discoveryPath
    }

    private init(editingID: ArchiveItemID?, kind: ArchiveKind, listenDate: Timestamp) {
        self.editingID = editingID
        self.kind = kind
        title = ""
        artist = ""
        genreIDs = []
        tags = []
        rating = Self.defaultRating
        memo = ""
        self.listenDate = listenDate
        releaseDate = nil
        albumID = nil
        highlightTrackTitles = []
        platformIDs = [:]
        artworkURL = nil
        coverImage = nil
        label = ""
        albumTitle = nil
        distributor = nil
        releaseType = nil
        checkIDs = []
        sampleArtist = ""
        sampleTitle = ""
        discoveryPath = nil
    }

    /// 크레이트에서 고른 곡으로 채운다(DIG-004-F). 발견 경로도 기록으로 옮긴다(DIG-005-C).
    public mutating func fill(from crateItem: CrateItem) {
        let track = crateItem.track
        kind = .track
        title = track.title
        artist = track.artist
        albumTitle = track.albumTitle.map(ReleaseType.removingSuffix(from:))
        artworkURL = track.artworkURL
        releaseDate = track.releaseDate
        platformIDs = track.platformIDs
        highlightTrackTitles = []
        releaseType = nil
        discoveryPath = crateItem.discoveryPath
    }

    /// 제목과 아티스트가 공백 제외 1자 이상이어야 저장 버튼을 켠다(ARC-001).
    public var canSave: Bool {
        !Self.isBlank(title) && !Self.isBlank(artist)
    }

    /// 저장을 막는 첫 위반. 장르 미선택 → 메모 길이 → 샘플 원곡 길이 순(ARC-001).
    public func validate() -> ArchiveDraftError? {
        if genreIDs.isEmpty { return .genreRequired }
        if memo.count > Self.memoLimit { return .memoTooLong }
        if max(sampleArtist.count, sampleTitle.count) > Self.sampleSourceLimit { return .sampleSourceTooLong }
        return nil
    }

    /// 0~5 사이 0.5 단위로 맞춘다(ARC-002).
    public mutating func setRating(_ value: Double) {
        let stepped = (value / Self.ratingStep).rounded() * Self.ratingStep
        rating = min(max(stepped, Self.ratingRange.lowerBound), Self.ratingRange.upperBound)
    }

    public func item(id: ArchiveItemID, calendar: any ArchiveCalendar) -> ArchiveItem {
        ArchiveItem(
            id: id, kind: kind, title: title, artist: artist, genreIDs: genreIDs, tags: tags, rating: rating,
            memo: memo.isEmpty ? nil : memo, listenDate: listenDate, releaseDate: releaseDate.map(calendar.startOfDay),
            albumID: albumID, highlightTrackTitles: highlightTrackTitles, platformIDs: platformIDs,
            artworkURL: artworkURL, coverImage: coverImage, label: label, albumTitle: albumTitle,
            distributor: distributor, albumType: kind == .album ? releaseType?.rawValue : nil, checkIDs: checkIDs,
            sampleSource: SampleSource(artist: sampleArtist, title: sampleTitle), discoveryPath: discoveryPath
        )
    }

    private static func isBlank(_ text: String) -> Bool {
        text.allSatisfy(\.isWhitespace)
    }
}
