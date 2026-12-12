import RIBs

@MainActor
public protocol SearchBuildable: Buildable {
    func build(listener: any SearchListener) -> any SearchRouting
}

/// 부모(Root)가 부르는 계약.
@MainActor
public protocol SearchRouting: ViewableRouting {
    /// 기록이 바뀌었을 때 검색 결과 하트를 다시 그린다(ARC-003-D).
    func refresh()
}
