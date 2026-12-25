/// 음악 인식으로 찾은 곡(#72). 커버·앨범·발매일은 제목·아티스트로 카탈로그를 검색해 채운다.
public struct RecognizedTrack: Equatable, Sendable {
    public let title: String
    public let artist: String
    /// 인식 출처가 알려줄 때만 있다.
    public let appleMusicID: String?

    public init(title: String, artist: String, appleMusicID: String? = nil) {
        self.title = title
        self.artist = artist
        self.appleMusicID = appleMusicID
    }
}
