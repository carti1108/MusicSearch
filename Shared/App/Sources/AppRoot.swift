import RIBs
import SharedFeatureArchive
import SharedFeatureArchiveEditor
import SharedFeatureArchiveFolder
import SharedFeatureArchiveFolderDetail
import SharedFeatureCrate
import SharedFeatureDigging
import SharedFeatureGenreMap
import SharedFeatureMusicRecognition
import SharedFeatureMyChecklist
import SharedFeatureSearch
import SharedFeatureSettings
import SharedFeatureStats

// 조립 모듈(ADR-0016, ADR-0019). 피처 Impl을 아는 곳은 여기 하나다.

/// 플랫폼 진입점. `start`/`stop`으로 RIB 트리를 시작하고 끝낸다.
@MainActor
public final class AppRoot<Factory: AppViewFactory> {
    private let router: RootRouter<Factory.RootView>

    public init(viewFactory: Factory, environment: AppEnvironment) {
        let component = RootComponent(environment: environment)
        router = RootRouter(
            interactor: RootInteractor(),
            viewController: viewFactory.makeRootView(),
            builders: RootBuilders(
                archive: ArchiveBuilder(dependency: component, viewFactory: viewFactory),
                genreMap: GenreMapBuilder(dependency: component, viewFactory: viewFactory),
                folders: ArchiveFolderBuilder(dependency: component, viewFactory: viewFactory),
                folderDetail: ArchiveFolderDetailBuilder(dependency: component, viewFactory: viewFactory),
                editor: ArchiveEditorBuilder(dependency: component, viewFactory: viewFactory),
                search: SearchBuilder(dependency: component, viewFactory: viewFactory),
                settings: SettingsBuilder(dependency: component, viewFactory: viewFactory),
                checklist: MyChecklistBuilder(dependency: component, viewFactory: viewFactory),
                stats: StatsBuilder(dependency: component, viewFactory: viewFactory),
                digging: DiggingBuilder(dependency: component, viewFactory: viewFactory),
                crate: CrateBuilder(dependency: component, viewFactory: viewFactory),
                musicRecognition: environment.musicRecognizer.map {
                    MusicRecognitionBuilder(
                        dependency: MusicRecognitionComponent(root: component, musicRecognizer: $0), viewFactory: viewFactory
                    )
                }
            )
        )
    }

    /// 루트 RIB이 활성 상태인지.
    public var isRunning: Bool { router.interactor.isActive }

    public func start(host: some ViewHost<Factory.RootView>) {
        router.launch(from: host)
    }

    /// 시작 전이거나 이미 끝났으면 아무 일도 하지 않는다.
    public func stop() { router.shutdown() }

    /// 처리했으면 `true`. `false`면 플랫폼이 기본 동작(앱 종료 등)을 한다.
    public func handleBackPress() -> Bool { router.handleBackPress() }
}
