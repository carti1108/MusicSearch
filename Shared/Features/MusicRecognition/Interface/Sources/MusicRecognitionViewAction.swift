import SharedSearchDomain

public enum MusicRecognitionViewAction: Equatable, Sendable {
    /// 처음부터 새로 듣는다(듣기 시작, 다시 듣기).
    case listenTapped
    /// 듣기나 검색을 멈춘다.
    case cancelTapped
    /// 실패한 단계부터 다시 한다. 곡을 이미 알아냈으면 듣지 않고 검색만 한다(SRC-013-H).
    case retryTapped
    case trackTapped(id: CatalogID)
    /// 뒤로 가기.
    case closeTapped
}
