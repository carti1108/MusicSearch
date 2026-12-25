#if DEBUG
import Foundation
import IOSPlatform
import os
import SharedArchiveData
import SharedArchiveDomain
import SharedArchiveTesting
import SwiftData

/// DEBUG 실행 인자 `-seedMockArchive`가 있으면 빈 저장소에 Example과 같은 목 기록을 넣는다.
@MainActor
enum MockArchiveSeed {
    static let launchArgument = "-seedMockArchive"
    private static let logger = Logger(subsystem: "MusicSearch", category: "MockArchiveSeed")

    static var isRequested: Bool {
        ProcessInfo.processInfo.arguments.contains(launchArgument)
    }

    /// 저장소가 비었을 때만 넣는다. 목 ID는 UUID가 아니라서(ARC-003) 새 UUID로 바꿔 저장한다.
    static func seedIfEmpty(modelContainer: ModelContainer) async {
        let repository = ArchiveRepositoryImpl(local: ArchiveLocalDataSourceImpl(modelContainer: modelContainer))
        do {
            guard try await repository.fetchItems().isEmpty else { return }
            for item in ArchiveItem.mocks {
                try await repository.add(item.withID(ArchiveItemID(UUID().uuidString)))
            }
        } catch {
            logger.error("목 기록을 넣지 못했습니다: \(error.localizedDescription, privacy: .public)")
        }
    }
}

private extension ArchiveItem {
    func withID(_ newID: ArchiveItemID) -> ArchiveItem {
        ArchiveItem(
            id: newID, kind: kind, title: title, artist: artist, genreIDs: genreIDs, tags: tags, rating: rating,
            memo: memo, listenDate: listenDate, releaseDate: releaseDate, albumID: albumID,
            highlightTrackTitles: highlightTrackTitles, platformIDs: platformIDs, artworkURL: artworkURL,
            coverImage: coverImage, label: label, albumTitle: albumTitle, distributor: distributor,
            albumType: albumType, checkIDs: checkIDs, sampleSource: sampleSource, discoveryPath: discoveryPath
        )
    }
}
#endif
