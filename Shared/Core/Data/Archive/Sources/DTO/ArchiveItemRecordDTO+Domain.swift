import SharedArchiveDomain
import SharedCommonDomain

extension ArchiveItemRecordDTO {
    init(_ item: ArchiveItem) {
        self.init(
            id: item.id.rawValue,
            kind: item.kind.rawValue,
            title: item.title,
            artist: item.artist,
            genreIDs: item.genreIDs,
            tags: item.tags,
            rating: item.rating,
            memo: item.memo,
            listenDateSince1970: item.listenDate.secondsSince1970,
            releaseDateSince1970: item.releaseDate?.secondsSince1970,
            albumID: item.albumID?.rawValue,
            highlightTrackTitles: item.highlightTrackTitles,
            platformIDs: item.platformIDs,
            artworkURL: item.artworkURL,
            coverImage: item.coverImage,
            label: item.label,
            albumTitle: item.albumTitle,
            distributor: item.distributor,
            albumType: item.albumType,
            checkIDs: item.checkIDs.map(\.rawValue).sorted(),
            sampleArtist: item.sampleSource?.artist,
            sampleTitle: item.sampleSource?.title,
            discoveryOriginTitle: item.discoveryPath?.originTitle,
            discoveryOriginArtist: item.discoveryPath?.originArtist,
            discoveryClue: item.discoveryPath?.clue
        )
    }

    var domain: ArchiveItem {
        ArchiveItem(
            id: ArchiveItemID(id),
            kind: ArchiveKind(rawValue: kind) ?? .track,
            title: title,
            artist: artist,
            genreIDs: genreIDs,
            tags: tags,
            rating: rating,
            memo: memo,
            listenDate: Timestamp(secondsSince1970: listenDateSince1970),
            releaseDate: releaseDateSince1970.map(Timestamp.init(secondsSince1970:)),
            albumID: albumID.map(ArchiveItemID.init),
            highlightTrackTitles: highlightTrackTitles,
            platformIDs: platformIDs,
            artworkURL: artworkURL,
            coverImage: coverImage,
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
}
