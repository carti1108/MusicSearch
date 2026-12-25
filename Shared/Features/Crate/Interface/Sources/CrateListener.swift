import SharedArchiveDomain

@MainActor
public protocol CrateListener: AnyObject {
    /// 담은 곡에서 다시 디깅한다(DIG-004-D).
    func didRequestDigging(from item: CrateItem)
    /// 그 곡으로 채운 새 기록 화면을 연다(DIG-004-F).
    func didRequestRecording(_ item: CrateItem)
    /// 크레이트에서 곡을 뺐다. 부모가 크레이트를 보이는 화면을 다시 불러온다.
    func didChangeCrate()
    func didCloseCrate()
}
