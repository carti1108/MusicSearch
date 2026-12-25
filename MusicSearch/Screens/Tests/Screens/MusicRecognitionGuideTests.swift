@testable import IOSScreens
import SharedFeatureMusicRecognitionInterface
import SharedSearchDomain
import Testing

private let alison = RecognizedTrack(title: "Alison", artist: "Slowdive")

/// 음악 인식 화면 글자와 버튼(SRC-013).
final class MusicRecognitionGuideTests {
    @Test func 듣기전일때_안내는_듣기시작버튼을보이는지() throws {
        // given / when
        let guide = try #require(MusicRecognitionGuide(.ready))

        // then
        #expect(guide.title == "음악을 듣고 곡을 찾아요")
        #expect(guide.buttons == [.init(title: "듣기 시작", action: .send(.listenTapped))])
        #expect(!guide.isBusy)
    }

    @Test(arguments: [MusicRecognitionViewState.listening, .searching(alison)])
    func 듣거나검색하는중일때_안내는_취소버튼을보이는지(state: MusicRecognitionViewState) throws {
        // given / when
        let guide = try #require(MusicRecognitionGuide(state))

        // then
        #expect(guide.buttons == [.init(title: "취소", action: .send(.cancelTapped))])
        #expect(guide.isBusy)
    }

    @Test(arguments: [
        (MusicRecognitionFailure.notFound, "곡을 찾지 못했어요", "음악이 나오는 쪽으로 더 가까이 대고 다시 시도해 주세요."),
        (.networkFailed, "곡 정보를 불러오지 못했어요", "인터넷 연결을 확인하고 다시 시도해 주세요."),
    ])
    func 다시해볼수있는실패일때_안내는_정책문구와다시시도를보이는지(
        failure: MusicRecognitionFailure, title: String, message: String
    ) throws {
        // given / when
        let guide = try #require(MusicRecognitionGuide(.failed(failure)))

        // then
        #expect(guide.title == title)
        #expect(guide.message == message)
        #expect(guide.buttons == [.init(title: "다시 시도", action: .send(.retryTapped))])
    }

    @Test func 마이크권한을거부했을때_안내는_설정열기를먼저보이는지() throws {
        // given / when
        let guide = try #require(MusicRecognitionGuide(.failed(.microphonePermissionDenied)))

        // then
        #expect(guide.title == "마이크를 쓸 수 없어요")
        #expect(guide.message == "설정에서 마이크 접근을 허용하면 음악을 듣고 곡을 찾을 수 있어요.")
        #expect(guide.buttons == [
            .init(title: "설정 열기", action: .openSettings),
            .init(title: "다시 시도", action: .send(.retryTapped)),
        ])
    }

    @Test func 카탈로그에곡이없을때_안내는_인식한곡과다시듣기를보이는지() throws {
        // given / when
        let guide = try #require(MusicRecognitionGuide(.failed(.notInCatalog(alison))))

        // then
        #expect(guide.title == "검색 결과가 없습니다.")
        #expect(guide.message == "Alison · Slowdive")
        #expect(guide.buttons == [.init(title: "다시 듣기", action: .send(.listenTapped))])
    }

    @Test func 후보를보일때_안내는_없고인식한곡을읽어주는지() {
        // given
        let state = MusicRecognitionViewState.found(alison, candidates: [])

        // when / then
        #expect(MusicRecognitionGuide(state) == nil)
        #expect(MusicRecognitionDisplay.announcement(state) == "Alison · Slowdive, 기록할 곡을 골라 주세요")
    }
}
