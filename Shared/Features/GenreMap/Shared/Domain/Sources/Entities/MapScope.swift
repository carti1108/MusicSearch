/// 지도 보기 범위(MAP-001).
public enum MapScope: Hashable, Sendable {
    /// 모든 세부장르.
    case all
    /// 내 영역과 인접 미개척만.
    case nearby
}
