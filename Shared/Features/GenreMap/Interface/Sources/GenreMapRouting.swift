import RIBs

/// 부모(Root)가 부르는 계약.
@MainActor
public protocol GenreMapRouting: ViewableRouting {
    /// 기록이 바뀌었을 때 위계를 다시 판정한다(저장 뒤 내 영역 전환).
    func refresh()
    /// 세부장르 시트를 닫는다. 시트의 기록에서 다른 탭의 화면으로 넘어갈 때 부른다(DIG-003-A).
    func dismissSheet()
}
