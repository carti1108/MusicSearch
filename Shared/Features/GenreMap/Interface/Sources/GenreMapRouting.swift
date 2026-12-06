import RIBs

/// 부모(Root)가 부르는 계약.
@MainActor
public protocol GenreMapRouting: ViewableRouting {
    /// 기록이 바뀌었을 때 위계를 다시 판정한다(MAP-002 저장 뒤 내 영역 전환).
    func refresh()
}
