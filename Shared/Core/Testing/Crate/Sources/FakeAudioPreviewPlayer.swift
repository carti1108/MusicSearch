import SharedCommonDomain

/// 재생 요청을 기록하고, 테스트가 진행·끝·실패·끊김을 직접 보내는 가짜 재생기.
@MainActor
public final class FakeAudioPreviewPlayer: AudioPreviewPlayer {
    public private(set) var playedURLs: [String] = []
    public private(set) var playedInfos: [AudioPreviewInfo] = []
    public private(set) var stopCount = 0
    private var continuation: AsyncStream<AudioPreviewEvent>.Continuation?

    public init() {}

    public func play(url: String, info: AudioPreviewInfo) -> AsyncStream<AudioPreviewEvent> {
        continuation?.finish()
        playedURLs.append(url)
        playedInfos.append(info)
        let (stream, continuation) = AsyncStream.makeStream(of: AudioPreviewEvent.self)
        self.continuation = continuation
        return stream
    }

    public func stop() {
        stopCount += 1
        continuation?.finish()
        continuation = nil
    }

    /// 지금 재생 중인 스트림에 보낸다.
    public func send(_ event: AudioPreviewEvent) {
        continuation?.yield(event)
    }
}
