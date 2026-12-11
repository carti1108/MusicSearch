public enum GenreCrateViewAction: Equatable, Sendable {
    /// 처음 보일 때 한 번 불러온다.
    case appeared
    case closeTapped
    case retryTapped
    /// 하트. 저장하지 않은 곡이면 바로 저장하고, 이 화면에서 저장한 곡이면 그 기록을 지운다(MAP-002).
    case likeTapped(id: String)
}
