/// 스마트 폴더 종류(ARC-006, ARC-007).
public enum FolderType: Hashable, Sendable {
    case custom
    case releaseYear(Int)
    case listenYear(Int)
    case releaseMonth(year: Int, month: Int)
    case listenMonth(year: Int, month: Int)
    case releaseWeek(year: Int, month: Int, week: Int)
    case listenWeek(year: Int, month: Int, week: Int)
    case genre(id: String)
    case rating(Int)
}
