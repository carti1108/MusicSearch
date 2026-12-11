@MainActor
public protocol GenreCrateListener: AnyObject {
    /// 하트로 기록을 저장하거나 지웠다. 부모가 기록을 보이는 화면을 다시 불러온다(MAP-002, 내 영역 전환).
    func didChangeArchive()
    func didCloseGenreCrate()
}
