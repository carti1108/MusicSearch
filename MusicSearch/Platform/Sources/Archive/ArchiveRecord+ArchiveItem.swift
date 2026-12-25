import Foundation
import SharedArchiveDomain
import SharedCommonDomain

/// 저장 구조와 Shared 도메인 항목 사이의 변환. 날짜는 1970년 기준 초, 이미지는 바이트 배열로 옮긴다.
extension ArchiveRecord {
    var archiveItem: ArchiveItem {
        ArchiveItem(
            id: ArchiveItemID(id.uuidString),
            kind: ArchiveKind(rawValue: kind) ?? .track,
            title: title,
            artist: artist,
            genreIDs: genres,
            tags: tags,
            rating: rating,
            memo: memo,
            listenDate: Timestamp(date: listenDate),
            releaseDate: releaseDate.map(Timestamp.init(date:)),
            albumID: albumID.map(ArchiveItemID.init),
            highlightTrackTitles: highlightTrackTitles,
            platformIDs: platformIDs,
            artworkURL: artworkURL,
            coverImage: coverImageData.map { [UInt8]($0) },
            label: label,
            albumTitle: albumTitle,
            distributor: distributor,
            albumType: albumType,
            checkIDs: Set(checkIDs.map { ChecklistItemID($0) }),
            sampleSource: SampleSource(artist: sampleArtist ?? "", title: sampleTitle ?? ""),
            discoveryPath: discoveryPath
        )
    }

    private var discoveryPath: DiscoveryPath? {
        guard let discoveryOriginTitle, let discoveryOriginArtist, let discoveryClue else { return nil }
        return DiscoveryPath(originTitle: discoveryOriginTitle, originArtist: discoveryOriginArtist, clue: discoveryClue)
    }

    /// ID를 뺀 모든 값을 항목 값으로 바꾼다.
    func apply(_ item: ArchiveItem) {
        kind = item.kind.rawValue
        title = item.title
        artist = item.artist
        genres = item.genreIDs
        tags = item.tags
        rating = item.rating
        memo = item.memo
        listenDate = item.listenDate.date
        releaseDate = item.releaseDate?.date
        albumID = item.albumID?.rawValue
        highlightTrackTitles = item.highlightTrackTitles
        platformIDs = item.platformIDs
        artworkURL = item.artworkURL
        coverImageData = item.coverImage.map { Data($0) }
        label = item.label
        albumTitle = item.albumTitle
        distributor = item.distributor
        albumType = item.albumType
        checkIDs = item.checkIDs.map(\.rawValue).sorted()
        sampleArtist = item.sampleSource?.artist
        sampleTitle = item.sampleSource?.title
        discoveryOriginTitle = item.discoveryPath?.originTitle
        discoveryOriginArtist = item.discoveryPath?.originArtist
        discoveryClue = item.discoveryPath?.clue
    }
}

extension Timestamp {
    init(date: Date) {
        self.init(secondsSince1970: date.timeIntervalSince1970)
    }

    var date: Date { Date(timeIntervalSince1970: secondsSince1970) }
}
