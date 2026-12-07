import SharedAppRoot
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveFolderDetailInterface
import SharedFeatureArchiveFolderInterface
import SharedFeatureArchiveInterface
import SharedFeatureGenreCrateInterface
import SharedFeatureGenreMapInterface
import SharedFeatureSearchInterface

/// Shared 화면 계약마다 iOS 화면을 만든다(#43). 지도·크레이트는 아직 자리표시다.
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
        HostedScreen { ArchiveFolderScreenView(model: $0) }
    }

    public func makeArchiveFolderDetailView() -> any ArchiveFolderDetailViewContract {
        HostedScreen { ArchiveFolderDetailScreenView(model: $0) }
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
        HostedScreen { SearchScreenView(model: $0) }
    }

    public func makeGenreMapView() -> any GenreMapViewContract {
        SlotHostedScreen(childDismissedAction: { (_: GenreMapSlot) in .crateDismissedByUser }) {
            (_: ScreenModel<GenreMapViewState, GenreMapViewAction>) in ComingSoonView(title: "2D 장르 맵")
        }
    }

    public func makeGenreCrateView() -> any GenreCrateViewContract {
        HostedScreen { (_: ScreenModel<GenreCrateViewState, GenreCrateViewAction>) in ComingSoonView(title: "크레이트") }
    }
}
