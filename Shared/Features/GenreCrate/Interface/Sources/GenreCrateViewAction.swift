public enum GenreCrateViewAction: Equatable, Sendable {
    /// 처음 보일 때 한 번 불러온다.
    case appeared
    case closeTapped
    case retryTapped
    /// 하트. 저장하지 않은 곡이면 바로 저장하고, 이 화면에서 저장한 곡이면 그 기록을 지운다(MAP-002).
    case likeTapped(id: String)
    /// 재생 버튼. 그 곡이 재생 중이면 멈추고, 아니면 그 곡만 재생한다(COM-009-E).
    case playTapped(id: String)
    /// 가운데 곡이 바뀌었다(스와이프·이전·다음). 재생 중이면 도착한 곡을 이어 재생한다(MAP-002).
    case centeredTrackChanged(id: String)
}
