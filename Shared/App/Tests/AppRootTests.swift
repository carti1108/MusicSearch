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
struct AppRootTests {
    @Test func 앱을만들었을때_start하면_루트뷰가보이고활성화되는지() {
        // given
        let factory = FakeAppViewFactory()
        let host = FakeHost()
        let app = AppRoot(viewFactory: factory)

        // when
        app.start(host: host)

        // then
        #expect(host.shown === factory.root)
        #expect(app.isRunning)
    }

    @Test func 시작한상태일때_stop하면_루트뷰가내려가고비활성화되는지() {
        // given
        let host = FakeHost()
        let app = AppRoot(viewFactory: FakeAppViewFactory())
        app.start(host: host)

        // when
        app.stop()

        // then
        #expect(host.shown == nil)
        #expect(!app.isRunning)
    }

    @Test func 시작하지않았을때_stop하면_아무일도일어나지않는지() {
        // given
        let app = AppRoot(viewFactory: FakeAppViewFactory())

        // when
        app.stop()

        // then
        #expect(!app.isRunning)
    }

    @Test func 자식이없는루트일때_뒤로가기를누르면_처리하지않는지() {
        // given
        let app = AppRoot(viewFactory: FakeAppViewFactory())
        app.start(host: FakeHost())

        // when
        let handled = app.handleBackPress()

        // then
        #expect(!handled)
    }
}
