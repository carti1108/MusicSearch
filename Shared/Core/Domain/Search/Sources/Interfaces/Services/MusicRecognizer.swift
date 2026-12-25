/// 주변에서 나오는 음악을 듣고 곡을 찾는 인식기의 포트(#72). 플랫폼이 구현한다.
/// 인식은 ShazamKit으로 한다(ADR-0025). ShazamKit 타입은 구현 안에만 둔다.
public protocol MusicRecognizer: Sendable {
    /// 마이크로 한 번 듣고 찾은 곡을 돌려준다. 부른 Task가 취소되면 듣기를 멈추고 `.cancelled`를 던진다.
    func recognize() async throws(MusicRecognizerError) -> RecognizedTrack
}
