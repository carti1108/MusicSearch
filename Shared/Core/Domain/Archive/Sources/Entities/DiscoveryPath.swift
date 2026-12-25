/// 발견 경로(DIG-005): 바로 전 출발점과 따라간 단서 하나.
/// 담은 때의 글자를 그대로 남긴다. 출발점 기록을 지우거나 이름을 고쳐도 바뀌지 않도록 기록 ID는 두지 않는다(DIG-005-F).
public struct DiscoveryPath: Equatable, Sendable {
    public let originTitle: String
    public let originArtist: String
    /// 따라간 단서. 예: `프로듀서 X`.
    public let clue: String

    public init(originTitle: String, originArtist: String, clue: String) {
        self.originTitle = originTitle
        self.originArtist = originArtist
        self.clue = clue
    }
}
