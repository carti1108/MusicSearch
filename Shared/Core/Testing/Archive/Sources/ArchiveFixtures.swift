import SharedArchiveDomain
import SharedCommonDomain

/// 테스트용 항목. 필요한 값만 바꿔 쓴다.
public func makeItem(
    id: String,
    kind: ArchiveKind = .track,
    title: String? = nil,
    artist: String = "artist",
    genreIDs: [String] = ["dream-pop"],
    tags: [String] = [],
    rating: Double = 3,
    listenDate: Timestamp = Timestamp(secondsSince1970: 0),
    releaseDate: Timestamp? = nil,
    albumID: ArchiveItemID? = nil,
    highlightTrackTitles: [String] = [],
    platformIDs: [String: String] = [:],
    checkIDs: Set<ChecklistItemID> = []
) -> ArchiveItem {
    ArchiveItem(
        id: ArchiveItemID(id),
        kind: kind,
        title: title ?? "title-\(id)",
        artist: artist,
        genreIDs: genreIDs,
        tags: tags,
        rating: rating,
        listenDate: listenDate,
        releaseDate: releaseDate,
        albumID: albumID,
        highlightTrackTitles: highlightTrackTitles,
        platformIDs: platformIDs,
        checkIDs: checkIDs
    )
}

/// UTC 기준 `yyyy-MM-dd HH:mm`의 Timestamp.
public func utc(_ year: Int, _ month: Int, _ day: Int, hour: Int = 0) -> Timestamp {
    let days = CivilDate(year: year, month: month, day: day).daysSince1970
    return Timestamp(secondsSince1970: Double(days * 86_400 + hour * 3_600))
}
