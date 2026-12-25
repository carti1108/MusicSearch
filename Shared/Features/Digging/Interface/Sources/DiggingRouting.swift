import RIBs

/// 부모(Root)가 부르는 계약.
@MainActor
public protocol DiggingRouting: ViewableRouting {
    /// 다른 화면이 크레이트를 바꿨을 때 담은 곡 표시를 다시 맞춘다.
    func refresh()
    /// 화면은 두고 듣거나 찾던 미리듣기만 멈춘다. 다른 탭에서 새로 디깅할 때 부른다(COM-009-M).
    func stopPreview()
}
