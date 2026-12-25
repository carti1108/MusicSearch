import SharedArchiveDomain
import SharedCommonDomain

extension CrateItemRecordDTO {
    init(_ item: CrateItem) {
        self.init(
            id: item.id.rawValue,
            title: item.track.title,
            artist: item.track.artist,
            albumTitle: item.track.albumTitle,
            artworkURL: item.track.artworkURL,
            releaseDay: item.track.releaseDate?.daysSince1970,
            platformIDs: item.track.platformIDs,
            discoveryOriginTitle: item.discoveryPath.originTitle,
            discoveryOriginArtist: item.discoveryPath.originArtist,
            discoveryClue: item.discoveryPath.clue,
            addedAtSince1970: item.addedAt.secondsSince1970
        )
    }

    var domain: CrateItem {
        CrateItem(
            id: CrateItemID(id),
            track: CrateTrack(
                title: title,
                artist: artist,
                albumTitle: albumTitle,
                artworkURL: artworkURL,
                releaseDate: releaseDay.map(CivilDate.init(daysSince1970:)),
                platformIDs: platformIDs
            ),
            discoveryPath: DiscoveryPath(originTitle: discoveryOriginTitle, originArtist: discoveryOriginArtist, clue: discoveryClue),
            addedAt: Timestamp(secondsSince1970: addedAtSince1970)
        )
    }
}
