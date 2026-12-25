import SharedAppRoot
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveInterface
import SharedFeatureCrateInterface
import SharedFeatureDiggingInterface
import SharedFeatureGenreMapInterface
import SharedFeatureMusicRecognitionInterface
import SharedFeatureMyChecklistInterface
import SharedFeatureSearchInterface
import SharedFeatureSettingsInterface
import SharedFeatureStatsInterface

/// Shared 화면 계약마다 iOS 화면을 만든다(#43).
@MainActor
public final class IOSViewFactory: AppViewFactory {
    public init() {}

    public func makeRootView() -> RootViewController {
        RootViewController()
    }

    public func makeArchiveView() -> any ArchiveViewContract {
        HostedScreen { ArchiveScreenView(model: $0) }
    }

    public func makeArchiveFolderView() -> any ArchiveFolderViewContract {
        HostedScreen(systemBackAction: .closeTapped) { ArchiveFolderScreenView(model: $0) }
    }

    /// 아카이브 탭에서는 쌓고, 통계 탭의 아티스트 기록 목록은 시트로 띄운다(ARC-024). 시트는 쓸어내려 닫을 수 있다.
    public func makeArchiveFolderDetailView(presentation: ArchiveFolderDetailPresentation) -> any ArchiveFolderDetailViewContract {
        switch presentation {
        case .stack:
            HostedScreen(systemBackAction: .closeTapped) { ArchiveFolderDetailScreenView(model: $0) }
        case .sheet:
            SheetHostedScreen(dismissAttemptAction: .closeTapped, blocksDismiss: { (_: ArchiveFolderDetailViewState) in false }) {
                ArchiveFolderDetailScreenView(model: $0, isSheet: true)
            }
        }
    }

    public func makeStatsView() -> any StatsViewContract {
        HostedScreen { StatsScreenView(model: $0) }
    }

    public func makeArchiveEditorView() -> any ArchiveEditorViewContract {
        SheetHostedScreen(
            dismissAttemptAction: .closeTapped,
            blocksDismiss: { (state: ArchiveEditorViewState) in state.hasUnsavedChanges || state.isSaving }
        ) {
            ArchiveEditorScreenView(model: $0)
        }
    }

    public func makeSearchView() -> any SearchViewContract {
        HostedScreen(systemBackAction: .closeTapped) { SearchScreenView(model: $0) }
    }

    public func makeMusicRecognitionView() -> any MusicRecognitionViewContract {
        HostedScreen(systemBackAction: .closeTapped) { MusicRecognitionScreenView(model: $0) }
    }

    public func makeDiggingView() -> any DiggingViewContract {
        HostedScreen(systemBackAction: .closeTapped) { DiggingScreenView(model: $0) }
    }

    public func makeCrateView() -> any CrateViewContract {
        HostedScreen(systemBackAction: .closeTapped) { CrateScreenView(model: $0) }
    }

    public func makeSettingsView() -> any SettingsViewContract {
        HostedScreen { SettingsScreenView(model: $0) }
    }

    /// 바꿀 때마다 저장하므로 쓸어내리기를 막지 않는다(ARC-022).
    public func makeMyChecklistView() -> any MyChecklistViewContract {
        SheetHostedScreen(dismissAttemptAction: .closeTapped, blocksDismiss: { (_: MyChecklistViewState) in false }) {
            MyChecklistScreenView(model: $0)
        }
    }

    public func makeGenreMapView() -> any GenreMapViewContract {
        HostedScreen { GenreMapScreenView(model: $0) }
    }
}
