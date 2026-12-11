/// 스마트 폴더 종류(ARC-006, ARC-007).
public enum FolderType: Hashable, Sendable {
    /// 태그 폴더(ARC-017-D). 대소문자 없이 같은 태그를 모은다.
    case tag(String)
    case releaseYear(Int)
    case listenYear(Int)
    case releaseMonth(year: Int, month: Int)
    case listenMonth(year: Int, month: Int)
    case releaseWeek(year: Int, month: Int, week: Int)
    case listenWeek(year: Int, month: Int, week: Int)
    case genre(id: String)
    case rating(Int)
}
