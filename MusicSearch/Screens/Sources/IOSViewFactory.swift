import SharedAppRoot
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveInterface
import SharedFeatureGenreCrateInterface
import SharedFeatureGenreMapInterface
import SharedFeatureMyChecklistInterface
import SharedFeatureSearchInterface
import SharedFeatureSettingsInterface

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

    public func makeArchiveFolderDetailView() -> any ArchiveFolderDetailViewContract {
        HostedScreen(systemBackAction: .closeTapped) { ArchiveFolderDetailScreenView(model: $0) }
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

    public func makeGenreCrateView() -> any GenreCrateViewContract {
        HostedScreen { GenreCrateScreenView(model: $0) }
    }
}
