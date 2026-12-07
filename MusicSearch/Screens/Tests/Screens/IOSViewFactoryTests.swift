import IOSScreens
import RIBs
import RIBsUIKit
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveInterface
import SharedFeatureGenreMapInterface
import Testing
import UIKit

@MainActor
private final class TestScreen: UIKitViewControllable {
    let uiviewController = UIViewController()
}

/// 화면 팩토리: Shared 계약마다 iOS 화면을 만든다(#43).
@MainActor
final class IOSViewFactoryTests {
    private let factory = IOSViewFactory()

    @Test func 아카이브화면을만들때_render하면_화면모델에상태가들어가는지() throws {
        // given
        let view = factory.makeArchiveView()
        let screen = try #require(view as? HostedScreen<ArchiveViewState, ArchiveViewAction, ArchiveScreenView>)

        // when
        view.render(ArchiveViewState(totalCount: 3))

        // then
        #expect(screen.model.state?.totalCount == 3)
    }

    @Test func 기록화면에검색이떠있을때_사용자가내려닫으면_검색닫힘동작을보내는지() throws {
        // given
        let view = factory.makeArchiveEditorView()
        let screen = try #require(
            view as? SlotHostedScreen<ArchiveEditorViewState, ArchiveEditorViewAction, ArchiveEditorSlot, ArchiveEditorScreenView>
        )
        var received: [ArchiveEditorViewAction] = []
        view.onAction = { received.append($0) }
        let search = TestScreen()
        view.show(search, in: .search)

        // when
        screen.childDismissedByUser(search.uiviewController)

        // then
        #expect(received == [.searchDismissedByUser])
    }

    @Test func 지도화면을만들때_크레이트시트를내려닫으면_크레이트닫힘동작을보내는지() throws {
        // given
        let view = factory.makeGenreMapView()
        let screen = try #require(view as? SlotHostedScreen<GenreMapViewState, GenreMapViewAction, GenreMapSlot, ComingSoonView>)
        var received: [GenreMapViewAction] = []
        view.onAction = { received.append($0) }
        let crate = TestScreen()
        view.show(crate, in: .crate)

        // when
        screen.childDismissedByUser(crate.uiviewController)

        // then
        #expect(received == [.crateDismissedByUser])
    }

    @Test func 루트화면을만들면_iOS셸인지() {
        #expect(factory.makeRootView() is RootViewController)
    }
}
