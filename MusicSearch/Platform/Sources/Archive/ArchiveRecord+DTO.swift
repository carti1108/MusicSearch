import Foundation
import SharedArchiveData

/// 저장 모델과 DTO 사이의 변환. 날짜는 1970년 기준 초, 이미지는 바이트 배열로 옮긴다.
extension ArchiveRecord {
    var dto: ArchiveItemRecordDTO {
        ArchiveItemRecordDTO(
            id: id.uuidString,
            kind: kind,
            title: title,
            artist: artist,
            genreIDs: genres,
            tags: tags,
            rating: rating,
            memo: memo,
            listenDateSince1970: listenDate.timeIntervalSince1970,
            releaseDateSince1970: releaseDate?.timeIntervalSince1970,
            albumID: albumID,
            highlightTrackTitles: highlightTrackTitles,
            platformIDs: platformIDs,
            artworkURL: artworkURL,
            coverImage: coverImageData.map { [UInt8]($0) },
            label: label,
            albumTitle: albumTitle,
            distributor: distributor,
            albumType: albumType,
            checkIDs: checkIDs,
            sampleArtist: sampleArtist,
            sampleTitle: sampleTitle,
            discoveryOriginTitle: discoveryOriginTitle,
            discoveryOriginArtist: discoveryOriginArtist,
            discoveryClue: discoveryClue
        )
    }

    /// ID를 뺀 모든 값을 DTO 값으로 바꾼다.
    func apply(_ dto: ArchiveItemRecordDTO) {
        kind = dto.kind
        title = dto.title
        artist = dto.artist
        genres = dto.genreIDs
        tags = dto.tags
        rating = dto.rating
        memo = dto.memo
        listenDate = Date(timeIntervalSince1970: dto.listenDateSince1970)
        releaseDate = dto.releaseDateSince1970.map(Date.init(timeIntervalSince1970:))
        albumID = dto.albumID
        highlightTrackTitles = dto.highlightTrackTitles
        platformIDs = dto.platformIDs
        artworkURL = dto.artworkURL
        coverImageData = dto.coverImage.map { Data($0) }
        label = dto.label
        albumTitle = dto.albumTitle
        distributor = dto.distributor
        albumType = dto.albumType
        checkIDs = dto.checkIDs
        sampleArtist = dto.sampleArtist
        sampleTitle = dto.sampleTitle
        discoveryOriginTitle = dto.discoveryOriginTitle
        discoveryOriginArtist = dto.discoveryOriginArtist
        discoveryClue = dto.discoveryClue
    }
}
