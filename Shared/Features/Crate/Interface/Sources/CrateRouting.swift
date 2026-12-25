import RIBs

/// 부모(Root)가 부르는 계약.
@MainActor
public protocol CrateRouting: ViewableRouting {
    /// 다른 화면이 크레이트나 아카이브를 바꿨을 때 다시 불러온다.
    func refresh()
}
