@MainActor
public protocol DiggingListener: AnyObject {
    /// 연결한 발매를 기록에 저장했다(DIG-006-E). 부모가 기록을 보이는 화면을 다시 불러온다.
    func didChangeArchive()
    /// 크레이트에 곡을 담았다. 부모가 크레이트를 보이는 화면을 다시 불러온다.
    func didChangeCrate()
    func didRequestCrate()
    func didCloseDigging()
}
