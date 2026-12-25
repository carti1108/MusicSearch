import SharedSearchDomain
import Testing

/// 정해 둔 결과를 바로 돌려주는 인식기.
private struct StubMusicRecognizer: MusicRecognizer {
    let result: Result<RecognizedTrack, MusicRecognizerError>

    func recognize() async throws(MusicRecognizerError) -> RecognizedTrack {
        try result.get()
    }
}

/// 취소될 때까지 듣기만 하는 인식기.
private struct ListeningMusicRecognizer: MusicRecognizer {
    func recognize() async throws(MusicRecognizerError) -> RecognizedTrack {
        do {
            try await Task.sleep(for: .seconds(60))
        } catch {
            throw .cancelled
        }
        throw .notFound
    }
}

/// 다른 모듈이 `MusicRecognizer`를 구현하고 쓸 수 있는지(#114). 실제 인식기의 동작은 검증하지 않는다.
struct MusicRecognizerTests {
    @Test func AppleMusicID가없는곡일때_인식하면_제목과아티스트만돌려주는지() async throws {
        // given
        let recognizer: any MusicRecognizer = StubMusicRecognizer(
            result: .success(RecognizedTrack(title: "Alison", artist: "Slowdive"))
        )

        // when
        let track = try await recognizer.recognize()

        // then
        #expect(track.title == "Alison")
        #expect(track.artist == "Slowdive")
        #expect(track.appleMusicID == nil)
    }

    @Test(arguments: [MusicRecognizerError.microphonePermissionDenied, .notFound, .networkFailed])
    func 인식할수없을때_인식하면_이유를구분해던지는지(reason: MusicRecognizerError) async {
        // given
        let recognizer: any MusicRecognizer = StubMusicRecognizer(result: .failure(reason))

        // when / then
        await #expect(throws: reason) {
            try await recognizer.recognize()
        }
    }

    @Test func 듣는중일때_Task를취소하면_취소에러를던지는지() async {
        // given
        let recognizer: any MusicRecognizer = ListeningMusicRecognizer()
        let listening = Task { try await recognizer.recognize() }

        // when
        listening.cancel()

        // then
        await #expect(throws: MusicRecognizerError.cancelled) {
            try await listening.value
        }
    }
}
