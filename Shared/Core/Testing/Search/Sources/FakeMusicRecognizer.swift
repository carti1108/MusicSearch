import SharedSearchDomain

/// 정해 둔 결과를 바로 돌려주는 가짜 인식기. 결과가 없으면 부른 Task가 취소될 때까지 듣고 `.cancelled`를 던진다.
@MainActor
public final class FakeMusicRecognizer: MusicRecognizer {
    public var result: Result<RecognizedTrack, MusicRecognizerError>?
    public private(set) var recognizeCount = 0
    /// 취소되어 듣기를 멈춘 횟수.
    public private(set) var cancelCount = 0

    public init(result: Result<RecognizedTrack, MusicRecognizerError>? = nil) {
        self.result = result
    }

    public func recognize() async throws(MusicRecognizerError) -> RecognizedTrack {
        recognizeCount += 1
        if let result { return try result.get() }
        while !Task.isCancelled {
            try? await Task.sleep(for: Self.listeningInterval)
        }
        cancelCount += 1
        throw .cancelled
    }

    private static let listeningInterval: Duration = .seconds(60)
}
