/// 아카이브에 곡으로 기록한 곡. 크레이트에서 뺄 때 제목·아티스트가 같으면 같은 곡으로 본다(MAP-002).
public struct RecordedTrack: Hashable, Sendable {
    public let title: String
    public let artist: String

    public init(title: String, artist: String) {
        self.title = title
        self.artist = artist
    }
}

extension CrateTrack {
    public var recorded: RecordedTrack { RecordedTrack(title: title, artist: artist) }
}
