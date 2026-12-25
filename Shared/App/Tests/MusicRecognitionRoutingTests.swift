import RIBs
import SharedAppRoot
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveInterface
import SharedFeatureMusicRecognitionInterface
import SharedFeatureSearchInterface
import SharedNetworkInfrastructure
import SharedNetworkTesting
import SharedSearchDomain
import SharedSearchTesting
import SharedTimeTesting
import Testing

/// 곡·앨범 검색이 같은 응답을 받아도 읽히도록 두 키를 함께 둔다(ADR-0025 백엔드 검색).
private let songJSON = """
{"tracks":[{"id":"101","title":"Alison","artist":"Slowdive","albumId":"55","albumTitle":"Souvlaki",
  "artworkUrl":"https://a/640.jpg","releaseDate":"1993-05-17"}],
 "albums":[]}
"""

/// 음악 인식 연결(SRC-013): 검색 화면 → 인식 화면 → 고른 곡으로 채운 기록 화면.
@MainActor
final class MusicRecognitionRoutingTests {
    private let factory = FakeAppViewFactory()
    private let recognizer = FakeMusicRecognizer()
    private var app: AppRoot<FakeAppViewFactory>?

    private var root: FakeRootView { factory.root }
    private var recognitionState: MusicRecognitionViewState? { factory.musicRecognitions.views.last?.state }
    private var editorState: ArchiveEditorViewState? { factory.editors.views.last?.state }

    /// 검색 화면까지 연다.
    private func openSearch(items: [ArchiveItem] = [], recognizer: FakeMusicRecognizer?) async {
        let backend = [response(200, songJSON), response(200, songJSON)]
        let (environment, _) = makeEnvironment(items: items, backend: backend, musicRecognizer: recognizer)
        let app = AppRoot(viewFactory: factory, environment: environment)
        app.start(host: FakeHost())
        self.app = app
        factory.archive.views[0].onAction?(.addTapped)
        await runCurrent()
    }

    private func search(_ action: SearchViewAction) async {
        factory.searches.views.last?.onAction?(action)
        await runCurrent()
    }

    private func recognition(_ action: MusicRecognitionViewAction) async {
        factory.musicRecognitions.views.last?.onAction?(action)
        await runCurrent()
    }

    private var firstCandidate: CatalogTrack? {
        guard case .found(_, let candidates) = recognitionState else { return nil }
        return candidates.first
    }

    /// 인식 화면에서 후보가 나올 때까지 기다린 뒤 첫 곡을 고르고 기록 화면을 연다.
    private func pickFirstCandidate() async {
        await runUntil { firstCandidate != nil }
        guard let track = firstCandidate else { return }
        await recognition(.trackTapped(id: track.id))
        await runUntil { !factory.editors.views.isEmpty }
        factory.editors.views.last?.onAction?(.appeared)
        await runCurrent()
    }

    @Test func 검색화면에서_음악인식을누르면_인식화면을검색화면위에쌓고듣는지() async {
        // given
        await openSearch(recognizer: recognizer)

        // when
        await search(.recognizeMusicTapped)

        // then
        #expect(root.children(in: .stack(.archive)).count == 2)
        #expect(recognitionState == .listening)
    }

    @Test func 곡을인식했을때_후보를고르면_그곡으로채운기록화면을모달로여는지() async {
        // given
        recognizer.result = .success(.mock)
        await openSearch(recognizer: recognizer)
        await search(.recognizeMusicTapped)

        // when
        await pickFirstCandidate()

        // then
        #expect(root.children(in: .modal).count == 1)
        #expect(editorState?.screenTitle == "새 기록 추가")
        #expect(editorState?.draft.title == "Alison")
        #expect(editorState?.draft.artist == "Slowdive")
        #expect(editorState?.draft.albumTitle == "Souvlaki")
    }

    @Test func 인식한곡으로연기록화면을_닫으면_인식화면의후보로돌아가는지() async {
        // given
        recognizer.result = .success(.mock)
        await openSearch(recognizer: recognizer)
        await search(.recognizeMusicTapped)
        await pickFirstCandidate()

        // when
        _ = app?.handleBackPress()

        // then
        #expect(root.children(in: .modal).isEmpty)
        #expect(root.children(in: .stack(.archive)).count == 2)
    }

    @Test func 인식화면이열려있을때_뒤로가기를누르면_인식화면만빼는지() async {
        // given
        await openSearch(recognizer: recognizer)
        await search(.recognizeMusicTapped)

        // when
        let handled = app?.handleBackPress()

        // then
        #expect(handled == true)
        #expect(root.children(in: .stack(.archive)).count == 1)
    }

    @Test func 인식화면이열려있을때_닫기를누르면_인식화면만빼는지() async {
        // given
        await openSearch(recognizer: recognizer)
        await search(.recognizeMusicTapped)

        // when
        await recognition(.closeTapped)

        // then
        #expect(root.children(in: .stack(.archive)).count == 1)
    }

    @Test func 인식화면이열려있을때_검색화면을닫으면_둘다빼고듣기를멈추는지() async {
        // given
        await openSearch(recognizer: recognizer)
        await search(.recognizeMusicTapped)

        // when
        await search(.closeTapped)
        await runUntil { recognizer.cancelCount == 1 }

        // then
        #expect(root.children(in: .stack(.archive)).isEmpty)
        #expect(recognizer.cancelCount == 1)
    }

    @Test func 인식기가없는플랫폼일때_음악인식을요청해도_검색화면에머무는지() async {
        // given
        await openSearch(recognizer: nil)

        // when
        await search(.recognizeMusicTapped)

        // then
        #expect(factory.searches.views.last?.state?.canRecognizeMusic != true)
        #expect(root.children(in: .stack(.archive)).count == 1)
        #expect(factory.musicRecognitions.views.isEmpty)
    }
}
