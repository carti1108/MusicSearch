import RIBs
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveInterface
import SharedFeatureCrateInterface
import SharedFeatureDiggingInterface
import SharedFeatureGenreMapInterface
import SharedFeatureSearchInterface
import SharedFeatureMusicRecognitionInterface
import SharedFeatureMyChecklistInterface
import SharedFeatureSettingsInterface
import SharedFeatureStatsInterface

/// 플랫폼이 구현하는 앱 전체 뷰 팩토리. 화면별 팩토리를 모두 따른다.
/// 루트 뷰만 연관 타입이다. `LaunchRouter`·`ViewHost`가 구체 뷰 타입을 요구한다.
@MainActor
public protocol AppViewFactory:
    ArchiveViewFactory, ArchiveFolderViewFactory, ArchiveFolderDetailViewFactory, ArchiveEditorViewFactory,
    SearchViewFactory, GenreMapViewFactory, SettingsViewFactory, MyChecklistViewFactory, StatsViewFactory,
    MusicRecognitionViewFactory, DiggingViewFactory, CrateViewFactory
{
    associatedtype RootView: RootViewControllable
    func makeRootView() -> RootView
}
