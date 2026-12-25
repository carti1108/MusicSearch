import SharedArchiveDomain

public enum CrateViewAction: Equatable, Sendable {
    /// 불러오지 못했을 때 다시 불러온다.
    case retryTapped
    /// 30초 미리듣기를 시작하거나 멈춘다(COM-009).
    case previewTapped(id: CrateItemID)
    case recordTapped(id: CrateItemID)
    /// 담은 곡에서 다시 디깅한다(DIG-004-D).
    case digTapped(id: CrateItemID)
    case removeTapped(id: CrateItemID)
    /// 뒤로 가기.
    case closeTapped
}
