import RIBs
import SharedAppRoot
import Testing

@MainActor
struct AppRootTests {
    @Test func 앱을만들었을때_start하면_루트뷰가보이고아카이브와장르맵탭을붙이는지() {
        // given
        let factory = FakeAppViewFactory()
        let host = FakeHost()
        let app = AppRoot(viewFactory: factory, environment: makeEnvironment().environment)

        // when
        app.start(host: host)

        // then
        #expect(host.shown === factory.root)
        #expect(app.isRunning)
        #expect(factory.root.children(in: .tab(.archive)).count == 1)
        #expect(factory.root.children(in: .tab(.genreMap)).count == 1)
    }

    @Test func 앱을만들었을때_start하면_설정화면을설정탭에붙이는지() {
        // given
        let factory = FakeAppViewFactory()
        let app = AppRoot(viewFactory: factory, environment: makeEnvironment().environment)

        // when
        app.start(host: FakeHost())

        // then
        #expect(factory.root.children(in: .tab(.settings)).count == 1)
        #expect(factory.settings.views.count == 1)
    }

    @Test func 시작한상태일때_stop하면_루트뷰가내려가고비활성화되는지() {
        // given
        let host = FakeHost()
        let app = AppRoot(viewFactory: FakeAppViewFactory(), environment: makeEnvironment().environment)
        app.start(host: host)

        // when
        app.stop()

        // then
        #expect(host.shown == nil)
        #expect(!app.isRunning)
    }

    @Test func 시작하지않았을때_stop하면_아무일도일어나지않는지() {
        // given
        let app = AppRoot(viewFactory: FakeAppViewFactory(), environment: makeEnvironment().environment)

        // when
        app.stop()

        // then
        #expect(!app.isRunning)
    }

    @Test func 탭만있을때_뒤로가기를누르면_처리하지않는지() {
        // given
        let app = AppRoot(viewFactory: FakeAppViewFactory(), environment: makeEnvironment().environment)
        app.start(host: FakeHost())

        // when
        let handled = app.handleBackPress()

        // then
        #expect(!handled)
    }
}
