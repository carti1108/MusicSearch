import RIBs

/// 부모(Root)가 부르는 계약.
@MainActor
public protocol ArchiveRouting: ViewableRouting {
    /// 기록이 바뀌었을 때 목록을 다시 불러온다.
    func refresh()
    /// 그 세부장르 하나로 거른 목록을 보인다(MAP-001 "아카이브에서 보기").
    func applyGenreFilter(_ genreID: String)
}
