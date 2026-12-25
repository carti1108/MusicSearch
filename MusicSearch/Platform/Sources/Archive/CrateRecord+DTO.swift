import Foundation
import SharedArchiveData

/// 저장 모델과 DTO 사이의 변환. 담은 때는 1970년 기준 초로 옮긴다.
extension CrateRecord {
    convenience init(id: UUID, dto: CrateItemRecordDTO) {
        self.init(
            id: id,
            title: dto.title,
            artist: dto.artist,
            albumTitle: dto.albumTitle,
            artworkURL: dto.artworkURL,
            releaseDay: dto.releaseDay,
            platformIDs: dto.platformIDs,
            discoveryOriginTitle: dto.discoveryOriginTitle,
            discoveryOriginArtist: dto.discoveryOriginArtist,
            discoveryClue: dto.discoveryClue,
            addedAt: Date(timeIntervalSince1970: dto.addedAtSince1970)
        )
    }

    var dto: CrateItemRecordDTO {
        CrateItemRecordDTO(
            id: id.uuidString,
            title: title,
            artist: artist,
            albumTitle: albumTitle,
            artworkURL: artworkURL,
            releaseDay: releaseDay,
            platformIDs: platformIDs,
            discoveryOriginTitle: discoveryOriginTitle,
            discoveryOriginArtist: discoveryOriginArtist,
            discoveryClue: discoveryClue,
            addedAtSince1970: addedAt.timeIntervalSince1970
        )
    }
}
