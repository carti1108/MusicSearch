import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureMusicRecognitionInterface
import SharedSearchDomain

/// 음악 인식 화면의 Dependency. 인식기가 있는 플랫폼에서만 만든다(SRC-013-B).
final class MusicRecognitionComponent: Component<RootComponent>, MusicRecognitionDependency {
    let musicRecognizer: any MusicRecognizer

    var searchCatalogUseCase: any SearchCatalogUseCase { dependency.searchCatalogUseCase }
    var fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase { dependency.fetchArchiveRecordIndexUseCase }
    var sleeper: any Sleeper { dependency.sleeper }

    init(root: RootComponent, musicRecognizer: any MusicRecognizer) {
        self.musicRecognizer = musicRecognizer
        super.init(dependency: root)
    }
}
