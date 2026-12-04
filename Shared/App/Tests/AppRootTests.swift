import RIBs
import SharedAppRoot
import Testing

@MainActor
final class FakeRootView: RootViewControllable {}

@MainActor
final class FakeAppViewFactory: AppViewFactory {
    let root = FakeRootView()
    func makeRootView() -> FakeRootView { root }
}

@MainActor
final class FakeHost: ViewHost {
    private(set) var shown: FakeRootView?
    func show(_ view: FakeRootView) { shown = view }
    func hide(_ view: FakeRootView) { if shown === view { shown = nil } }
}

@MainActor
@Suite("AppRoot")
struct AppRootTests {
    @Test("start하면 루트 뷰가 호스트에 보이고 루트 RIB이 활성화된다")
    func startShowsRootViewAndActivates() {
        // Given
        let factory = FakeAppViewFactory()
        let host = FakeHost()
        let app = AppRoot(viewFactory: factory)

        // When
        app.start(host: host)

        // Then
        #expect(host.shown === factory.root)
        #expect(app.isRunning)
    }

    @Test("stop하면 루트 뷰가 내려가고 루트 RIB이 비활성화된다")
    func stopHidesRootViewAndDeactivates() {
        // Given
        let host = FakeHost()
        let app = AppRoot(viewFactory: FakeAppViewFactory())
        app.start(host: host)

        // When
        app.stop()

        // Then
        #expect(host.shown == nil)
        #expect(!app.isRunning)
    }

    @Test("시작 전에 stop해도 아무 일도 일어나지 않는다")
    func stopBeforeStartIsNoOp() {
        // Given
        let app = AppRoot(viewFactory: FakeAppViewFactory())

        // When
        app.stop()

        // Then
        #expect(!app.isRunning)
    }

    @Test("자식이 없는 루트에서 뒤로가기는 처리하지 않는다")
    func backPressAtRootIsNotHandled() {
        // Given
        let app = AppRoot(viewFactory: FakeAppViewFactory())
        app.start(host: FakeHost())

        // When
        let handled = app.handleBackPress()

        // Then
        #expect(!handled)
    }
}
