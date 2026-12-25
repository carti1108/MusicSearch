import RIBs

/// 부모(Root)가 부르는 계약.
@MainActor
public protocol CrateRouting: ViewableRouting {
    /// 다른 화면이 크레이트나 아카이브를 바꿨을 때 다시 불러온다.
    func refresh()
    /// 화면은 두고 듣거나 찾던 미리듣기만 멈춘다. 다른 탭에서 새로 디깅할 때 부른다(COM-009-M).
    func stopPreview()
}
