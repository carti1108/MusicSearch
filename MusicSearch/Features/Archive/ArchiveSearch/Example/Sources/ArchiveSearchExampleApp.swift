import SwiftUI
import ComposableArchitecture
import FeatureArchiveSearch
import ArchiveDomain
import ArchiveSharedTesting

@main
struct ArchiveSearchExampleApp: App {
    var body: some Scene {
        WindowGroup {
            // 앱에서는 보관함 NavigationStack 안에 열리므로 같은 구조로 띄운다 (.searchable 표시).
            NavigationStack {
                ArchiveSearchView(
                    store: Store(initialState: ArchiveSearchFeature.State()) {
                        ArchiveSearchFeature()
                    } withDependencies: {
                        $0.archiveRepository = MockArchiveRepository(tracks: [
                            .stub(title: "Supernova", artist: "aespa", genres: ["K-Pop"], rating: 4.5),
                            .stub(title: "Ditto", artist: "NewJeans", genres: ["K-Pop", "R&B"], rating: 5),
                            .stub(title: "Creep", artist: "Radiohead", genres: ["Rock"], rating: 4)
                        ])
                        $0.continuousClock = ImmediateClock()
                    }
                )
            }
            .preferredColorScheme(.dark)
        }
    }
}
