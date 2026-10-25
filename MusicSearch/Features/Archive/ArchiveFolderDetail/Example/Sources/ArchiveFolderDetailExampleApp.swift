import SwiftUI
import ComposableArchitecture
import FeatureArchiveFolderDetail
import ArchiveDomain
import MSDomain
import ArchiveSharedTesting
import MSTesting

@main
struct ArchiveFolderDetailExampleApp: App {
    var body: some Scene {
        WindowGroup {
            ArchiveFolderDetailView(
                store: Store(initialState: ArchiveFolderDetailFeature.State(folderItem: .stub())) {
                    ArchiveFolderDetailFeature()
                } withDependencies: {
                    $0.archiveRepository = MockArchiveRepository(tracks: [
                        .stub(title: "Supernova", artist: "aespa", genres: ["Pop"], rating: 4.5),
                        .stub(title: "Ditto", artist: "NewJeans", genres: ["Pop", "R&B"], rating: 5),
                        .stub(title: "Hype Boy", artist: "NewJeans", genres: ["Pop", "R&B", "Dance"], rating: 4)
                    ])
                    $0.exportPlaylistUseCase = MockExportPlaylistUseCase()
                    $0.getMusicAccessTokenUseCase = MockGetMusicAccessTokenUseCase()
                    $0.authorizeMusicUseCase = MockAuthorizeMusicUseCase()
                }
            )
        }
    }
}

extension FolderItem {
    static func stub() -> FolderItem {
        FolderItem(title: "Pop", subtitle: "3곡", type: .genre(name: "Pop"))
    }
}

