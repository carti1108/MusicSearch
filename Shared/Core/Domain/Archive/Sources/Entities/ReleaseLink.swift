/// 기록이나 크레이트의 곡과 연결한 외부 발매(DIG-006-E). `platformIDs`에 넣어 저장한다.
public struct ReleaseLink: Equatable, Sendable {
    /// 발매를 찾은 출처(`itunes` 등).
    public let provider: String
    public let releaseID: String
    public let artistID: String

    public init(provider: String, releaseID: String, artistID: String) {
        self.provider = provider
        self.releaseID = releaseID
        self.artistID = artistID
    }

    /// 저장해 둔 연결. 같은 출처의 발매 ID와 아티스트 ID가 모두 있어야 한다.
    public init?(platformIDs: [String: String]) {
        let releaseSuffix = PlatformIDKey.release(provider: "")
        let providers = platformIDs.keys.filter { $0.hasSuffix(releaseSuffix) }.map { String($0.dropLast(releaseSuffix.count)) }
        for provider in providers.sorted() {
            guard let releaseID = platformIDs[PlatformIDKey.release(provider: provider)],
                  let artistID = platformIDs[PlatformIDKey.artist(provider: provider)] else { continue }
            self.init(provider: provider, releaseID: releaseID, artistID: artistID)
            return
        }
        return nil
    }

    public var platformIDs: [String: String] {
        [PlatformIDKey.release(provider: provider): releaseID, PlatformIDKey.artist(provider: provider): artistID]
    }
}
