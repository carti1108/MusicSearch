/// 장르 칩과 추가 후보 한 개. 이름을 모르는 ID(장르 맵을 아직 못 불러옴)는 ID를 이름으로 쓴다.
public struct ArchiveEditorGenre: Equatable, Identifiable, Sendable {
    public let id: String
    public let displayName: String

    public init(id: String, displayName: String) {
        self.id = id
        self.displayName = displayName
    }
}
